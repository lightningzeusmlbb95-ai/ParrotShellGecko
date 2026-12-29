package com.parrotshell.gecko.tools

object PixisetScraper {
    val collectorJs: String = """
        (() => {
          const scoreSrcset = (ss) => !ss ? 0 : ss.split(',').map(p => {
            const m = p.trim().match(/(\d+)(w|x)$/i);
            return m ? parseInt(m[1], 10) : 0;
          }).reduce((a, b) => Math.max(a, b), 0);
          const seen = new Map();
          for (const img of document.querySelectorAll('img')) {
            const parentLink = img.closest('a[href]');
            const candidates = [
              img.dataset.original, img.dataset.full, img.dataset.src,
              parentLink && /\.(jpe?g|png|webp)(\?|$)/i.test(parentLink.href) ? parentLink.href : null,
              img.currentSrc, img.src
            ].filter(Boolean);
            if (!candidates.length) continue;
            const best = candidates[0];
            const stem = best.split('?')[0].replace(/(_thumb|_sm|_md|_s|_m)(?=\.[^.]+$)/i, '');
            const score = scoreSrcset(img.getAttribute('srcset') || '') * 1000000 + (img.naturalWidth || 0) * (img.naturalHeight || 0);
            if (!seen.has(stem) || score > seen.get(stem).score) seen.set(stem, { url: best, score });
          }
          return JSON.stringify(Array.from(seen.values()).map(x => x.url));
        })();
    """.trimIndent()
}
