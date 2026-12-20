() => {
  const out = { width: innerWidth, overflowX: document.documentElement.scrollWidth > innerWidth + 1, smallText: [], outside: [] };
  document.querySelectorAll('svg').forEach((svg, i) => {
    const vb = svg.viewBox.baseVal;
    if (!vb || !vb.width) return;
    const box = svg.getBoundingClientRect();
    const k = box.width / vb.width;
    svg.querySelectorAll('text').forEach(t => {
      const px = parseFloat(getComputedStyle(t).fontSize) * k;
      if (px < 12.5) out.smallText.push({ svg: i, text: t.textContent.trim().slice(0, 20), px: +px.toFixed(1) });
      const b = t.getBBox();
      if (b.x < vb.x || b.y < vb.y || b.x + b.width > vb.x + vb.width || b.y + b.height > vb.y + vb.height)
        out.outside.push({ svg: i, text: t.textContent.trim().slice(0, 20) });
    });
  });
  // page-skeleton.html から作ったページ（目次か冒頭の概要のあるページ）だけ、章の数と答えの1文を見る
  const secs = document.querySelector('main .toc, main > .mv') ? [...document.querySelectorAll('main > section')] : [];
  if (secs.length) {
    out.sections = secs.length;
    out.noAnswer = secs.filter(s => !s.querySelector(':scope > h2 + .ans')).map(s => (s.querySelector('h2')?.textContent || s.id).slice(0, 20));
  }
  out.ok = !out.overflowX && !out.smallText.length && !out.outside.length
    && (!secs.length || (secs.length >= 3 && secs.length <= 6 && !out.noAnswer.length));
  return JSON.stringify(out);
}
