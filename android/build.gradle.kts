allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
    val forceCompileSdk: (Project) -> Unit = { p ->
        if (p.extensions.findByName("android") is com.android.build.gradle.BaseExtension) {
            (p.extensions.getByName("android") as com.android.build.gradle.BaseExtension)
                .compileSdkVersion(36)
        }
    }
    if (project.state.executed) {
        forceCompileSdk(project)
    } else {
        project.afterEvaluate { forceCompileSdk(this) }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
