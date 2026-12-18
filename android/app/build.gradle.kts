plugins {

    id("com.android.application")

    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration

    id("dev.flutter.flutter-gradle-plugin")

}



android {


    namespace = "com.example.lifedrop"


    compileSdk = 37


    ndkVersion = flutter.ndkVersion




    compileOptions {


        // Required for flutter_local_notifications

        isCoreLibraryDesugaringEnabled = true


        sourceCompatibility = JavaVersion.VERSION_17


        targetCompatibility = JavaVersion.VERSION_17


    }




    defaultConfig {


        applicationId = "com.example.lifedrop"


        minSdk = flutter.minSdkVersion


        targetSdk = 37


        versionCode = flutter.versionCode


        versionName = flutter.versionName


    }




    buildTypes {


        release {


            signingConfig = signingConfigs.getByName("debug")


        }


    }


}





kotlin {


    compilerOptions {


        jvmTarget.set(
            org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
        )


    }


}





dependencies {


    // Required for flutter_local_notifications

    coreLibraryDesugaring(
        "com.android.tools:desugar_jdk_libs:2.1.4"
    )


}





flutter {


    source = "../.."


}