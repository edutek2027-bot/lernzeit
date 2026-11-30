{{flutter_js}}
{{flutter_build_config}}

// Render the app inside the phone frame (#app) defined in index.html.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.getElementById("app"),
    });
    await appRunner.runApp();
    const loading = document.getElementById("loading");
    if (loading) loading.remove();
  },
});
