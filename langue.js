// La langue de la page de téléchargement : celle choisie avant, sinon celle du navigateur (français ou anglais).
// Chargé dans <head> : la bonne langue est posée avant le premier affichage.
(() => {
  const TITRE = { fr: 'Ahome · Télécharger pour Windows', en: 'Ahome · Download for Windows' };
  const lire = () => { try { return localStorage.getItem('ahome-page-langue'); } catch { return null; } };
  const garder = (l) => { try { localStorage.setItem('ahome-page-langue', l); } catch { /* navigation privée : rien à garder */ } };
  const poser = (l) => {
    document.documentElement.lang = l;
    document.title = TITRE[l];
  };
  const choisie = lire();
  poser(choisie === 'fr' || choisie === 'en' ? choisie : /^fr/i.test(navigator.language || 'fr') ? 'fr' : 'en');
  document.addEventListener('DOMContentLoaded', () => {
    const bouton = document.getElementById('langue');
    bouton.hidden = false;
    bouton.addEventListener('click', () => {
      const autre = document.documentElement.lang === 'fr' ? 'en' : 'fr';
      poser(autre);
      garder(autre);
    });
  });
})();
