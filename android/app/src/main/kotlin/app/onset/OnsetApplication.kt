package app.onset

import android.app.Application
import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterJNI
import io.flutter.embedding.engine.loader.FlutterLoader
import java.util.concurrent.Executors

class OnsetApplication : Application() {
    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        FlutterInjector.setInstance(
            FlutterInjector.Builder().setFlutterLoader(PatchedFlutterLoader()).build(),
        )
    }
}

private class PatchedFlutterLoader :
    FlutterLoader(FlutterJNI(), Executors.newCachedThreadPool()) {
    override fun ensureInitializationComplete(
        applicationContext: Context,
        args: Array<String>?,
    ) {
        val patch = CodePatches.load(applicationContext)
        super.ensureInitializationComplete(
            applicationContext,
            if (patch == null) {
                args
            } else {
                (args ?: emptyArray()) + "--aot-shared-library-name=${patch.path}"
            },
        )
    }
}
