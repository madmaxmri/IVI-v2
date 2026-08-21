import QtQuick
import QtQuick3D

Node {
    id: node
    property bool doorOpen: false
    property bool leftDoorOpen: false
    property bool rightDoorOpen: false
    property bool anyDoorOpen: doorOpen || leftDoorOpen || rightDoorOpen
    property real leftDoorAngle: (doorOpen || leftDoorOpen) ? 38 : 0
    property real rightDoorAngle: (doorOpen || rightDoorOpen) ? -38 : 0

    Behavior on leftDoorAngle {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutCubic
        }
    }

    Behavior on rightDoorAngle {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutCubic
        }
    }

    // Resources
    Texture {
        id: textures_Thread_Normal_png_texture
        objectName: "textures\Thread-Normal.png"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/Thread-Normal.png"
    }
    Texture {
        id: textures_Fabric004_4K_Normal_jpg_texture
        objectName: "textures\Fabric004_4K_Normal.jpg"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/Fabric004_4K_Normal.jpg"
    }
    Texture {
        id: textures_Sidewall_png_texture
        objectName: "textures\Sidewall.png"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/Sidewall.png"
    }
    Texture {
        id: textures_Sidewall_Normal_png_texture
        objectName: "textures\Sidewall-Normal.png"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/Sidewall-Normal.png"
    }
    Texture {
        id: textures_Fabric004_4K_Color_jpg_texture
        objectName: "textures\Fabric004_4K_Color.jpg"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/Fabric004_4K_Color.jpg"
    }
    Texture {
        id: textures_color_png_texture
        objectName: "textures\color.png"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/color.png"
    }
    Texture {
        id: textures_normal_png_texture
        objectName: "textures\normal.png"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/normal.png"
    }
    Texture {
        id: textures_Thread_png_texture
        objectName: "textures\Thread.png"
        generateMipmaps: true
        mipFilter: Texture.Linear
        source: "maps/Thread.png"
    }
    PrincipledMaterial {
        id: rims_material
        objectName: "Rims"
        baseColor: "#ff0c0c0c"
        roughness: 0.10385113954544067
    }
    PrincipledMaterial {
        id: mirror_material
        objectName: "mirror"
    }
    PrincipledMaterial {
        id: metal___Black_rough_material
        objectName: "Metal - Black rough"
        baseColor: "#ff030303"
        roughness: 0.1668432354927063
    }
    PrincipledMaterial {
        id: brake_Disc_material
        objectName: "Brake Disc"
    }
    PrincipledMaterial {
        id: thread_material
        objectName: "Thread"
        baseColorMap: textures_Thread_png_texture
        roughness: 0.3999999761581421
        normalMap: textures_Thread_Normal_png_texture
    }
    PrincipledMaterial {
        id: sidewall_material
        objectName: "Sidewall"
        baseColorMap: textures_Sidewall_png_texture
        roughness: 0.3999999761581421
        normalMap: textures_Sidewall_Normal_png_texture
    }
    PrincipledMaterial {
        id: car_main_paint_material
        objectName: "car main paint"
        baseColor: "#ffc0c4ca"
        roughness: 0.32
        specularAmount: 0.65
    }
    PrincipledMaterial {
        id: grill_material
        objectName: "grill"
        baseColor: "#ffcccccc"
        baseColorMap: textures_color_png_texture
        normalMap: textures_normal_png_texture
    }
    PrincipledMaterial {
        id: glass_mid_tint_material
        objectName: "Glass mid tint"
        baseColor: "#ff656565"
    }
    PrincipledMaterial {
        id: interior_material
        objectName: "interior"
        baseColor: "#ffcccccc"
        roughness: 0.3999999761581421
    }
    PrincipledMaterial {
        id: seats_material
        objectName: "seats"
        baseColor: "#ffcccccc"
        roughness: 0.3999999761581421
    }
    PrincipledMaterial {
        id: non_lustrous_metal_material
        objectName: "non lustrous metal"
        baseColor: "#ff030305"
        roughness: 0.5527864098548889
    }
    PrincipledMaterial {
        id: carbon_fibre_material
        objectName: "carbon fibre"
        baseColor: "#ffcccccc"
        baseColorMap: textures_Fabric004_4K_Color_jpg_texture
        roughness: 0.5
        normalMap: textures_Fabric004_4K_Normal_jpg_texture
    }
    PrincipledMaterial {
        id: glass_Amber_material
        objectName: "Glass Amber"
        baseColor: "#ffff3600"
        roughness: 0.13385820388793945
    }
    PrincipledMaterial {
        id: indicator_left_material
        objectName: "indicator left"
        baseColor: "#ffff0000"
        roughness: 0.7171570062637329
    }
    PrincipledMaterial {
        id: indicator_right_material
        objectName: "indicator right"
        baseColor: "#ffff0000"
        roughness: 0.7171570062637329
    }
    PrincipledMaterial {
        id: chrome_material
        objectName: "chrome"
    }
    PrincipledMaterial {
        id: glass_Clear_material
        objectName: "Glass Clear"
    }
    PrincipledMaterial {
        id: headlights_AHO_material
        objectName: "headlights AHO"
        baseColor: "#ffcccccc"
        roughness: 0.3999999761581421
    }
    PrincipledMaterial {
        id: headlights_main_material
        objectName: "headlights main"
        baseColor: "#ffcccccc"
        roughness: 0.3999999761581421
    }
    PrincipledMaterial {
        id: glass_Tint_max_material
        objectName: "Glass Tint max"
        baseColor: "#ff212121"
    }
    PrincipledMaterial {
        id: licence_plate_light_material
        objectName: "licence plate light"
        baseColor: "#ffcccccc"
        roughness: 0.3999999761581421
    }
    PrincipledMaterial {
        id: glass_rear_lights_main_material
        objectName: "Glass rear lights main"
        baseColor: "#ffff0000"
        roughness: 0.7171570062637329
    }
    PrincipledMaterial {
        id: ior_1_material
        objectName: "ior 1"
    }
    PrincipledMaterial {
        id: glass_rear_lights_DHO_material
        objectName: "Glass rear lights DHO"
        baseColor: "#ffff0000"
        roughness: 0.7171570062637329
    }
    PrincipledMaterial {
        id: calipers_material
        objectName: "calipers"
        baseColor: "#ffcc0100"
        roughness: 0.25826776027679443
    }

    // Nodes:
    Node {
        id: rootNode
        objectName: "RootNode"
        Model {
            id: tr_DEF_Wheel_Ft_R
            objectName: "TR.DEF-Wheel.Ft.R"
            position: Qt.vector3d(-83.8029, 31.3331, 153.422)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/tr_DEF_Wheel_Ft_R_mesh.mesh"
            materials: [
                rims_material,
                mirror_material,
                metal___Black_rough_material
            ]
            Model {
                id: roadster_080
                objectName: "roadster.080"
                position: Qt.vector3d(0.100258, 4.57764e-05, 1.22074e-05)
                source: "meshes/wheel_part3_001_mesh.mesh"
                materials: [
                    brake_Disc_material
                ]
            }
            Model {
                id: roadster_002
                objectName: "roadster.002"
                position: Qt.vector3d(0.0597706, 0, -1.15382e-08)
                source: "meshes/roadster_002_mesh.mesh"
                materials: [
                    thread_material,
                    sidewall_material
                ]
            }
        }
        Model {
            id: tr_DEF_Body
            objectName: "TR.DEF-Body"
            position: Qt.vector3d(0, 54.1371, -2.14175)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/front_Bumper_001_mesh.mesh"
            materials: [
                car_main_paint_material
            ]
            Model {
                id: roadster_005
                objectName: "roadster.005"
                position: Qt.vector3d(3.17767e-06, -2.22083, -0.359173)
                source: "meshes/plane_mesh.mesh"
                materials: [
                    grill_material
                ]
            }
            Model {
                id: roadster_007
                objectName: "roadster.007"
                position: Qt.vector3d(0.003219, -0.682503, 0.413236)
                source: "meshes/windshield_000_mesh.mesh"
                materials: [
                    glass_mid_tint_material
                ]
                Model {
                    id: roadster_082
                    objectName: "roadster.082"
                    position: Qt.vector3d(-0.003219, 0.682503, -0.413236)
                    source: "meshes/front_Bumper_001_001_mesh.mesh"
                    materials: [
                        car_main_paint_material
                    ]
                }
            }
            Model {
                id: roadster_008
                objectName: "roadster.008"
                position: Qt.vector3d(-1.33738e-06, -0.0489321, 0.217313)
                source: "meshes/cockpit_part1_001_mesh.mesh"
                materials: [
                    interior_material
                ]
            }
            Model {
                id: roadster_009
                objectName: "roadster.009"
                position: Qt.vector3d(0.000353906, 0.103066, -0.064742)
                source: "meshes/cockpit_part2_001_mesh.mesh"
                materials: [
                    seats_material
                ]
            }
            Model {
                id: roadster_010
                objectName: "roadster.010"
                position: Qt.vector3d(0.000352673, 0.289836, 0.397625)
                source: "meshes/cockpit_part3_001_mesh.mesh"
                materials: [
                    seats_material
                ]
            }
            Model {
                id: roadster_011
                objectName: "roadster.011"
                position: Qt.vector3d(0.00224999, -0.183268, 0.501365)
                source: "meshes/cockpit_part5_001_mesh.mesh"
                materials: [
                    mirror_material
                ]
            }
            Model {
                id: roadster_012
                objectName: "roadster.012"
                position: Qt.vector3d(0.000283331, -0.204842, 0.497011)
                source: "meshes/cockpit_part6_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_013
                objectName: "roadster.013"
                position: Qt.vector3d(-8.90344e-07, 1.16607, 0.371624)
                source: "meshes/cockpit_part7_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_014
                objectName: "roadster.014"
                position: Qt.vector3d(0.349208, -0.461997, 0.108345)
                source: "meshes/cockpit_part_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_015
                objectName: "roadster.015"
                position: Qt.vector3d(6.96629e-07, -0.465068, -0.0154398)
                source: "meshes/doors_001_001_mesh.mesh"
                materials: [
                    car_main_paint_material
                ]
            }
            Model {
                id: roadster_016
                objectName: "roadster.016"
                position: Qt.vector3d(-1.19209e-07, 0.772497, 0.384799)
                source: "meshes/entire_window_part11_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_017
                objectName: "roadster.017"
                position: Qt.vector3d(3.76254e-07, 0.331558, 0.396484)
                source: "meshes/entire_window_part4_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_018
                objectName: "roadster.018"
                position: Qt.vector3d(1.2666e-06, -0.682841, 0.275597)
                source: "meshes/entire_window_part5_001_mesh.mesh"
                materials: [
                    non_lustrous_metal_material
                ]
            }
            Model {
                id: roadster_019
                objectName: "roadster.019"
                position: Qt.vector3d(1.78814e-06, -0.769207, 0.241271)
                source: "meshes/entire_window_part6_001_mesh.mesh"
                materials: [
                    glass_mid_tint_material
                ]
            }
            Model {
                id: roadster_020
                objectName: "roadster.020"
                position: Qt.vector3d(1.97068e-06, -0.778634, 0.245204)
                source: "meshes/entire_window_part7_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_021
                objectName: "roadster.021"
                position: Qt.vector3d(1.52364e-06, -0.679982, 0.410645)
                source: "meshes/entire_window_part8_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_022
                objectName: "roadster.022"
                position: Qt.vector3d(-0.000411335, 1.14617, 0.367738)
                source: "meshes/roadster_022_mesh.mesh"
                materials: [
                    grill_material,
                    non_lustrous_metal_material
                ]
            }
            Model {
                id: roadster_024
                objectName: "roadster.024"
                position: Qt.vector3d(2.70456e-06, -2.19764, -0.426716)
                source: "meshes/front_bumper_2_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_025
                objectName: "roadster.025"
                position: Qt.vector3d(2.68593e-06, -1.92838, -0.138578)
                source: "meshes/front_fender_part1_001_mesh.mesh"
                materials: [
                    glass_Amber_material
                ]
            }
            Model {
                id: roadster_026
                objectName: "roadster.026"
                position: Qt.vector3d(2.59653e-06, -1.92845, -0.13849)
                source: "meshes/roadster_026_mesh.mesh"
                materials: [
                    metal___Black_rough_material,
                    indicator_left_material,
                    indicator_right_material
                ]
            }
            Model {
                id: roadster_027
                objectName: "roadster.027"
                position: Qt.vector3d(1.99303e-06, -1.13715, 0.0507575)
                source: "meshes/front_fender_part4_001_mesh.mesh"
                materials: [
                    chrome_material
                ]
            }
            Model {
                id: roadster_028
                objectName: "roadster.028"
                position: Qt.vector3d(2.61888e-06, -1.66702, -0.0485283)
                source: "meshes/front_fender_part_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_029
                objectName: "roadster.029"
                position: Qt.vector3d(3.03611e-06, -2.05803, -0.0400772)
                source: "meshes/headlights_part1_001_mesh.mesh"
                materials: [
                    glass_Clear_material
                ]
            }
            Model {
                id: roadster_030
                objectName: "roadster.030"
                position: Qt.vector3d(3.1814e-06, -2.0614, -0.0373032)
                source: "meshes/headlights_part2_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_031
                objectName: "roadster.031"
                position: Qt.vector3d(3.02866e-06, -2.06895, -0.0652905)
                source: "meshes/headlights_part3_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_032
                objectName: "roadster.032"
                position: Qt.vector3d(3.39001e-06, -2.08848, -0.052942)
                source: "meshes/roadster_032_mesh.mesh"
                materials: [
                    headlights_AHO_material,
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_033
                objectName: "roadster.033"
                position: Qt.vector3d(2.74554e-06, -2.01845, -0.0366402)
                source: "meshes/roadster_033_mesh.mesh"
                materials: [
                    headlights_AHO_material,
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_034
                objectName: "roadster.034"
                position: Qt.vector3d(2.86847e-06, -2.01158, -0.0365824)
                source: "meshes/headlights_part7_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_035
                objectName: "roadster.035"
                position: Qt.vector3d(3.46079e-06, -2.01943, -0.0366485)
                source: "meshes/headlights_part8_001_mesh.mesh"
                materials: [
                    headlights_main_material
                ]
            }
            Model {
                id: roadster_036
                objectName: "roadster.036"
                position: Qt.vector3d(3.41982e-06, -2.00235, -0.0365048)
                source: "meshes/headlights_part9_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_037
                objectName: "roadster.037"
                position: Qt.vector3d(2.01538e-06, -2.02612, -0.0367048)
                source: "meshes/headlights_part_001_mesh.mesh"
                materials: [
                    glass_Clear_material
                ]
            }
            Model {
                id: roadster_038
                objectName: "roadster.038"
                position: Qt.vector3d(3.18512e-06, -2.2096, -0.0502466)
                source: "meshes/logo_001_mesh.mesh"
                materials: [
                    chrome_material
                ]
            }
            Model {
                id: roadster_039
                objectName: "roadster.039"
                position: Qt.vector3d(-0.00469379, 2.10289, 0.225131)
                source: "meshes/logo_part1_001_mesh.mesh"
                materials: [
                    chrome_material
                ]
            }
            Model {
                id: roadster_040
                objectName: "roadster.040"
                position: Qt.vector3d(3.10317e-06, -2.19461, -0.364583)
                source: "meshes/radiator_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_041
                objectName: "roadster.041"
                position: Qt.vector3d(-0.00144308, -2.15949, -0.309577)
                source: "meshes/radiator_part3_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_042
                objectName: "roadster.042"
                source: "meshes/wheel_part29_001_003_mesh.mesh"
                materials: [
                    mirror_material
                ]
            }
            Model {
                id: roadster_043
                objectName: "roadster.043"
                position: Qt.vector3d(-9.05246e-07, 1.98821, -0.271724)
                source: "meshes/rear_bumper_part1_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_044
                objectName: "roadster.044"
                position: Qt.vector3d(-2.09734e-06, 2.11306, -0.172426)
                source: "meshes/rear_bumper_part2_001_mesh.mesh"
                materials: [
                    glass_Clear_material
                ]
            }
            Model {
                id: roadster_045
                objectName: "roadster.045"
                position: Qt.vector3d(-1.93343e-06, 2.10788, -0.171354)
                source: "meshes/rear_bumper_part3_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_046
                objectName: "roadster.046"
                position: Qt.vector3d(-2.07871e-06, 2.13507, 0.101365)
                source: "meshes/rear_bumper_part4_001_mesh.mesh"
                materials: [
                    glass_Tint_max_material
                ]
            }
            Model {
                id: roadster_047
                objectName: "roadster.047"
                position: Qt.vector3d(-2.10479e-06, 2.13056, 0.103528)
                source: "meshes/rear_bumper_part5_001_mesh.mesh"
                materials: [
                    non_lustrous_metal_material
                ]
            }
            Model {
                id: roadster_048
                objectName: "roadster.048"
                position: Qt.vector3d(-2.05636e-06, 2.132, 0.114187)
                source: "meshes/rear_bumper_part6_001_mesh.mesh"
                materials: [
                    glass_Clear_material
                ]
            }
            Model {
                id: roadster_049
                objectName: "roadster.049"
                position: Qt.vector3d(-2.03773e-06, 2.13195, 0.120879)
                source: "meshes/roadster_049_mesh.mesh"
                materials: [
                    metal___Black_rough_material,
                    licence_plate_light_material
                ]
            }
            Model {
                id: roadster_050
                objectName: "roadster.050"
                position: Qt.vector3d(-2.10479e-06, 2.10952, -0.171204)
                source: "meshes/rear_bumper_part_001_mesh.mesh"
                materials: [
                    glass_rear_lights_main_material
                ]
            }
            Model {
                id: roadster_051
                objectName: "roadster.051"
                position: Qt.vector3d(-1.6354e-06, 1.77879, -0.174903)
                source: "meshes/rear_fender_part1_001_mesh.mesh"
                materials: [
                    glass_Amber_material
                ]
            }
            Model {
                id: roadster_052
                objectName: "roadster.052"
                position: Qt.vector3d(-1.83284e-06, 1.77891, -0.175267)
                source: "meshes/roadster_052_mesh.mesh"
                materials: [
                    metal___Black_rough_material,
                    indicator_left_material,
                    indicator_right_material
                ]
            }
            Model {
                id: roadster_053
                objectName: "roadster.053"
                position: Qt.vector3d(-4.17233e-07, 0.803072, 0.386409)
                source: "meshes/rear_side_window_001_mesh.mesh"
                materials: [
                    glass_mid_tint_material
                ]
            }
            Model {
                id: roadster_054
                objectName: "roadster.054"
                position: Qt.vector3d(-7.0408e-07, 1.07896, 0.479554)
                source: "meshes/rear_window_001_mesh.mesh"
                materials: [
                    glass_mid_tint_material
                ]
            }
            Model {
                id: roadster_055
                objectName: "roadster.055"
                position: Qt.vector3d(-6.29574e-07, 1.13018, 0.466346)
                source: "meshes/rear_window_part2_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_056
                objectName: "roadster.056"
                position: Qt.vector3d(1.49012e-07, 0.137819, 0.58738)
                source: "meshes/roof_part1_001_mesh.mesh"
                materials: [
                    glass_Tint_max_material
                ]
            }
            Model {
                id: roadster_057
                objectName: "roadster.057"
                position: Qt.vector3d(6.44475e-07, 0.11081, 0.557)
                source: "meshes/roof_part2_001_mesh.mesh"
                materials: [
                    glass_Tint_max_material
                ]
            }
            Model {
                id: roadster_058
                objectName: "roadster.058"
                position: Qt.vector3d(5.55068e-07, 0.104899, 0.553037)
                source: "meshes/roof_part_001_mesh.mesh"
                materials: [
                    car_main_paint_material
                ]
            }
            Model {
                id: roadster_059
                objectName: "roadster.059"
                position: Qt.vector3d(5.36442e-07, -0.177109, 0.349986)
                source: "meshes/side_windows_001_mesh.mesh"
                materials: [
                    glass_mid_tint_material
                ]
            }
            Model {
                id: roadster_060
                objectName: "roadster.060"
                position: Qt.vector3d(-1.88127e-06, 2.04641, 0.277524)
                source: "meshes/spoiler_001_mesh.mesh"
                materials: [
                    car_main_paint_material
                ]
            }
            Model {
                id: roadster_061
                objectName: "roadster.061"
                position: Qt.vector3d(-1.9595e-06, 2.11179, 0.270163)
                source: "meshes/stop_signal_part1_001_mesh.mesh"
                materials: [
                    ior_1_material
                ]
            }
            Model {
                id: roadster_062
                objectName: "roadster.062"
                position: Qt.vector3d(-1.75834e-06, 2.084, 0.266578)
                source: "meshes/stop_signal_part2_001_mesh.mesh"
                materials: [
                    car_main_paint_material
                ]
            }
            Model {
                id: roadster_063
                objectName: "roadster.063"
                position: Qt.vector3d(-2.03028e-06, 2.10545, 0.27018)
                source: "meshes/stop_signal_part3_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_064
                objectName: "roadster.064"
                position: Qt.vector3d(-2.03028e-06, 2.11212, 0.270181)
                source: "meshes/stop_signal_part3_001_001_mesh.mesh"
                materials: [
                    glass_rear_lights_main_material
                ]
            }
            Model {
                id: roadster_065
                objectName: "roadster.065"
                position: Qt.vector3d(-2.23145e-06, 1.93561, 0.214757)
                source: "meshes/tail_Lights_part1_001_mesh.mesh"
                materials: [
                    glass_rear_lights_DHO_material
                ]
            }
            Model {
                id: roadster_066
                objectName: "roadster.066"
                position: Qt.vector3d(-1.46776e-06, 1.83743, 0.226512)
                source: "meshes/tail_Lights_part2_001_mesh.mesh"
                materials: [
                    glass_Clear_material
                ]
            }
            Model {
                id: roadster_067
                objectName: "roadster.067"
                position: Qt.vector3d(-1.68011e-06, 1.82939, 0.227038)
                source: "meshes/tail_Lights_part3_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_068
                objectName: "roadster.068"
                position: Qt.vector3d(-1.91852e-06, 1.914, 0.21458)
                source: "meshes/tail_Lights_part4_001_mesh.mesh"
                materials: [
                    carbon_fibre_material
                ]
            }
            Model {
                id: roadster_069
                objectName: "roadster.069"
                position: Qt.vector3d(-2.06381e-06, 1.81801, 0.226334)
                source: "meshes/tail_Lights_part5_001_mesh.mesh"
                materials: [
                    glass_rear_lights_main_material
                ]
            }
            Model {
                id: roadster_070
                objectName: "roadster.070"
                position: Qt.vector3d(3.53903e-07, -0.0882024, -0.252885)
                source: "meshes/bottom_001_mesh.mesh"
                materials: [
                    metal___Black_rough_material
                ]
            }
            Model {
                id: roadster_071
                objectName: "roadster.071"
                source: "meshes/wheel_part29_001_004_mesh.mesh"
                materials: [
                    mirror_material
                ]
            }
            Model {
                id: roadster_077
                objectName: "roadster.077"
                source: "meshes/wheel_part14_001_002_mesh.mesh"
                materials: [
                    mirror_material
                ]
            }
            Model {
                id: roadster_079
                objectName: "roadster.079"
                source: "meshes/wheel_part29_001_mesh.mesh"
                materials: [
                    mirror_material
                ]
            }
        }
        Model {
            id: leftDoorPanel
            objectName: "leftDoorPanel"
            visible: node.doorOpen || node.leftDoorOpen
            source: "#Cube"
            position: Qt.vector3d(-64, 56, 20)
            pivot: Qt.vector3d(0, 0, 34)
            eulerRotation: Qt.vector3d(0, node.leftDoorAngle, 0)
            scale: Qt.vector3d(0.022, 0.24, 0.66)
            materials: [
                car_main_paint_material
            ]
        }
        Model {
            id: rightDoorPanel
            objectName: "rightDoorPanel"
            visible: node.doorOpen || node.rightDoorOpen
            source: "#Cube"
            position: Qt.vector3d(64, 56, 20)
            pivot: Qt.vector3d(0, 0, 34)
            eulerRotation: Qt.vector3d(0, node.rightDoorAngle, 0)
            scale: Qt.vector3d(0.022, 0.24, 0.66)
            materials: [
                car_main_paint_material
            ]
        }
        Model {
            id: tr_DEF_WheelBrake_Ft_R
            objectName: "TR.DEF-WheelBrake.Ft.R"
            position: Qt.vector3d(-73.0719, 31.3379, 140.088)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/wheel_part8_001_mesh.mesh"
            materials: [
                calipers_material
            ]
        }
        Model {
            id: tr_DEF_Wheel_Ft_L
            objectName: "TR.DEF-Wheel.Ft.L"
            position: Qt.vector3d(83.8029, 31.3313, 153.418)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/tr_DEF_Wheel_Ft_L_mesh.mesh"
            materials: [
                rims_material,
                mirror_material,
                metal___Black_rough_material
            ]
            Model {
                id: roadster_072
                objectName: "roadster.072"
                position: Qt.vector3d(-0.100258, -4.56572e-05, 1.22074e-05)
                source: "meshes/wheel_part3_001_001_mesh.mesh"
                materials: [
                    brake_Disc_material
                ]
            }
            Model {
                id: roadster_001
                objectName: "roadster.001"
                position: Qt.vector3d(-0.0597706, 3.57628e-07, -1.15304e-08)
                source: "meshes/roadster_001_mesh.mesh"
                materials: [
                    thread_material,
                    sidewall_material
                ]
            }
        }
        Model {
            id: tr_DEF_WheelBrake_Ft_L
            objectName: "TR.DEF-WheelBrake.Ft.L"
            position: Qt.vector3d(83.8029, 31.3313, 153.418)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/wheel_part9_001_001_mesh.mesh"
            materials: [
                calipers_material
            ]
        }
        Model {
            id: tr_DEF_Wheel_Bk_L
            objectName: "TR.DEF-Wheel.Bk.L"
            position: Qt.vector3d(87.4251, 34.1271, -138.741)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/tr_DEF_Wheel_Bk_L_mesh.mesh"
            materials: [
                rims_material,
                mirror_material,
                metal___Black_rough_material
            ]
            Model {
                id: roadster_074
                objectName: "roadster.074"
                position: Qt.vector3d(-0.118483, -4.8399e-05, 1.29218e-05)
                source: "meshes/wheel_part3_001_002_mesh.mesh"
                materials: [
                    brake_Disc_material
                ]
            }
            Model {
                id: roadster_003
                objectName: "roadster.003"
                position: Qt.vector3d(-0.070636, 1.19209e-07, -1.23815e-08)
                source: "meshes/roadster_003_mesh.mesh"
                materials: [
                    thread_material,
                    sidewall_material
                ]
            }
        }
        Model {
            id: tr_DEF_WheelBrake_Bk_L
            objectName: "TR.DEF-WheelBrake.Bk.L"
            position: Qt.vector3d(87.4251, 34.1271, -138.741)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/wheel_part9_001_002_mesh.mesh"
            materials: [
                calipers_material
            ]
        }
        Model {
            id: tr_DEF_Wheel_Bk_R
            objectName: "TR.DEF-Wheel.Bk.R"
            position: Qt.vector3d(-84.0196, 34.1079, -138.74)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/tr_DEF_Wheel_Bk_R_mesh.mesh"
            materials: [
                rims_material,
                mirror_material,
                metal___Black_rough_material
            ]
            Model {
                id: roadster_076
                objectName: "roadster.076"
                position: Qt.vector3d(0.118483, 4.8399e-05, 1.29218e-05)
                source: "meshes/wheel_part3_001_003_mesh.mesh"
                materials: [
                    brake_Disc_material
                ]
            }
            Model {
                id: roadster_004
                objectName: "roadster.004"
                position: Qt.vector3d(0.070636, -1.19209e-07, -1.23818e-08)
                source: "meshes/roadster_004_mesh.mesh"
                materials: [
                    thread_material,
                    sidewall_material
                ]
            }
        }
        Model {
            id: tr_DEF_WheelBrake_Bk_R
            objectName: "TR.DEF-WheelBrake.Bk.R"
            position: Qt.vector3d(-84.0196, 34.1079, -138.74)
            rotation: Qt.quaternion(0.707107, -0.707107, 0, 0)
            scale: Qt.vector3d(100, 100, 100)
            source: "meshes/wheel_part9_001_003_mesh.mesh"
            materials: [
                calipers_material
            ]
        }
    }

    // Animations:
}
