import com.android.build.api.dsl.LibraryExtension
import org.gradle.api.Project
import org.gradle.api.ProjectEvaluationListener
import org.gradle.api.ProjectState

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

subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<LibraryExtension> {
            compileSdk = 36
        }
    }
}

// A few older Flutter plugins set compileSdk in their own build script after
// applying the Android library plugin. Re-apply the project-wide SDK after
// each project is evaluated so their AAR metadata is checked against the same
// API level as the application.
gradle.addListener(object : ProjectEvaluationListener {
    override fun beforeEvaluate(project: Project) = Unit

    override fun afterEvaluate(project: Project, state: ProjectState) {
        if (project.plugins.hasPlugin("com.android.library")) {
            project.extensions.configure<LibraryExtension> {
                compileSdk = 36
            }
        }
    }
})

// Keep Android plugin modules on the same compile SDK as the application.
// Some Flutter plugins (including file_picker) declare an older module-level
// compile SDK even though one of their transitive Android dependencies now
// requires API 36 at compile time.
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
