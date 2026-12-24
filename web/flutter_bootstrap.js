{{flutter_js}}
{{flutter_build_config}}

// Render the app inside the phone frame (#app) defined in index.html.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.getElementById("app"),
    });
    await appRunner.runApp();
    // Fill the bar, then fade the start screen out softly.
    const loading = document.getElementById("loading");
    if (loading) {
      const fill = loading.querySelector(".fill");
      const star = loading.querySelector(".star");
      if (fill) { fill.style.transition = "width .35s ease"; fill.style.animation = "none"; fill.style.width = "100%"; }
      if (star) { star.style.transition = "left .35s ease"; star.style.animation = "none"; star.style.left = "100%"; }
      setTimeout(() => loading.classList.add("done"), 350);
      setTimeout(() => loading.remove(), 900);
    }
  },
});
