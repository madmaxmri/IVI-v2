param(
    [string]$BridgeUsername = "vehicle_bridge",
    [string]$DashboardUsername = "vehicle_dashboard",
    [string]$MqttTopic = "vehicle/dashboard/state",
    [int]$MqttPort = 1883,
    [int]$CloudReceiverPort = 8080
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Assert-Username {
    param([string]$Username)

    if ($Username -notmatch '^[A-Za-z0-9_.-]+$') {
        throw "MQTT username '$Username' contains unsupported characters. Use letters, numbers, dot, underscore, or hyphen."
    }
}

function New-Secret {
    $bytes = [byte[]]::new(32)
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
    }
    finally {
        $rng.Dispose()
    }
    return [Convert]::ToBase64String($bytes).TrimEnd("=").Replace("+", "-").Replace("/", "_")
}

function Set-LfContent {
    param(
        [string]$Path,
        [string[]]$Value
    )

    $content = ($Value -join "`n") + "`n"
    [System.IO.File]::WriteAllText($Path, $content, [System.Text.Encoding]::ASCII)
}

Assert-Username -Username $BridgeUsername
Assert-Username -Username $DashboardUsername

if ($BridgeUsername -eq $DashboardUsername) {
    throw "Bridge and dashboard users must be different."
}

if ($MqttTopic -match "[`r`n]") {
    throw "MQTT topic must not contain newlines."
}

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$workspace = (Resolve-Path (Join-Path $scriptRoot "..")).Path
$envPath = Join-Path $workspace ".env"
$aclPath = Join-Path $workspace "mosquitto.acl"

$bridgePassword = New-Secret
$dashboardPassword = New-Secret

$volume = "${workspace}:/work"
$mosquittoCommand = "rm -f /work/passwords.new && mosquitto_passwd -b -c /work/passwords.new $BridgeUsername $bridgePassword && mosquitto_passwd -b /work/passwords.new $DashboardUsername $dashboardPassword && chown mosquitto:mosquitto /work/passwords.new && chmod 600 /work/passwords.new && mv /work/passwords.new /work/passwords"

docker run --rm -v $volume eclipse-mosquitto:2 sh -c $mosquittoCommand
if ($LASTEXITCODE -ne 0) {
    throw "Failed to update Mosquitto password file."
}

$aclContent = @(
    "user $BridgeUsername",
    "topic write $MqttTopic",
    "",
    "user $DashboardUsername",
    "topic read $MqttTopic"
)

Set-LfContent -Path $aclPath -Value $aclContent

$envContent = @(
    "MQTT_BIND_HOST=127.0.0.1",
    "MQTT_HOST=127.0.0.1",
    "MQTT_PORT=$MqttPort",
    "MQTT_TOPIC=$MqttTopic",
    "VEHICLE_DASHBOARD_MQTT=1",
    "VEHICLE_LOCAL_CAN_SIM=0",
    "VEHICLE_SCENARIO_SIM=0",
    "MQTT_BRIDGE_USERNAME=$BridgeUsername",
    "MQTT_BRIDGE_PASSWORD=$bridgePassword",
    "MQTT_DASHBOARD_USERNAME=$DashboardUsername",
    "MQTT_DASHBOARD_PASSWORD=$dashboardPassword",
    "",
    "# Legacy fallback variables for older local clients. Prefer the role-specific values above.",
    "MQTT_USERNAME=$DashboardUsername",
    "MQTT_PASSWORD=$dashboardPassword",
    "",
    "CLOUD_RECEIVER_HOST=0.0.0.0",
    "CLOUD_RECEIVER_BIND_HOST=127.0.0.1",
    "CLOUD_RECEIVER_PORT=$CloudReceiverPort",
    "HTTP_EXPORT_URL=http://localhost:$CloudReceiverPort/events"
)

Set-LfContent -Path $envPath -Value $envContent

Write-Host "Updated .env, passwords, and mosquitto.acl."
Write-Host "Restart the broker with: docker compose restart mqtt-broker"
