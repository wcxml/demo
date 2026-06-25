document.addEventListener('DOMContentLoaded', function () {
  var settingsBtn = document.getElementById('settings-btn');
  var settingsMenu = document.getElementById('settings-menu');
  if (settingsBtn && settingsMenu) {
    settingsBtn.addEventListener('click', function (e) {
      e.stopPropagation();
      var open = settingsMenu.classList.toggle('show');
      settingsBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    document.addEventListener('click', function (e) {
      if (!settingsBtn.contains(e.target) && !settingsMenu.contains(e.target)) {
        settingsMenu.classList.remove('show');
        settingsBtn.setAttribute('aria-expanded', 'false');
      }
    });
    settingsMenu.addEventListener('click', function (e) {
      e.stopPropagation();
    });
  }

  document.querySelectorAll('.copy-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
      var token = btn.getAttribute('data-copy');
      if (token && navigator.clipboard) {
        navigator.clipboard.writeText(token).then(function () {
          var old = btn.textContent;
          btn.textContent = '已复制';
          setTimeout(function () { btn.textContent = old; }, 1500);
        });
      }
    });
  });
});
