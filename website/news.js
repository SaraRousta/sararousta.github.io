const news = document.querySelector('#news-entries');
const more = document.querySelector('.show-more');
const less = document.querySelector('.show-less');
const status = document.querySelector('[role="status"]');
const years = [...news.querySelectorAll('.news-year')];
const entries = [...news.querySelectorAll('.news-entry')];
const pageSize = 5;
let visible = pageSize;

function render() {
  entries.forEach((entry, index) => {
    entry.closest('li').hidden = index >= visible;
  });
  years.forEach(year => {
    year.hidden = !year.querySelector('li:not([hidden]) > .news-entry');
  });
  more.hidden = visible >= entries.length;
  less.hidden = visible <= pageSize;
}

function revealLinkedEntry() {
  const id = location.hash.slice(1);
  if (!id) return;
  const target = document.getElementById(id);
  const entry = target?.closest('.news-entry');
  const index = entries.indexOf(entry);
  if (index >= visible) {
    visible = Math.ceil((index + 1) / pageSize) * pageSize;
    render();
  }
  if (index >= 0) target.scrollIntoView();
}

function announceCount() {
  status.textContent = `Showing ${Math.min(visible, entries.length)} of ${entries.length} news entries.`;
}

more.addEventListener('click', () => {
  const first = entries[visible];
  visible += pageSize;
  render();
  first.querySelector('a').focus();
  announceCount();
});

less.addEventListener('click', () => {
  visible = Math.max(pageSize, visible - pageSize);
  render();
  (less.hidden ? more : less).focus();
  announceCount();
});

render();
revealLinkedEntry();
window.addEventListener('hashchange', revealLinkedEntry);
