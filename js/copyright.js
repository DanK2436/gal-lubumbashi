(function () {
  var founded = 2025;
  var current = new Date().getFullYear();
  var years = current > founded ? founded + "-" + current : String(founded);
  var text = "© " + years + " GAL - Groupement des Artisans de Lubumbashi. Tous droits réservés.";
  document.querySelectorAll("[data-gal-copyright]").forEach(function (node) {
    node.textContent = text;
  });
})();
