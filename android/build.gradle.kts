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
}

// Keep Android plugin modules on the same compile SDK as the application.
// Some Flutter plugins (including file_picker) declare an older module-level
// compile SDK even though one of their transitive Android dependencies now
// requires API 36 at compile time.
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
