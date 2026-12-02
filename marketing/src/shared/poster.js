/* DiskDeck 海报窗口模拟器：界面文案按语言存放在 PACKS，
   窗口骨架由 renderPoster 生成。 */

const PACKS = {
  en: {
    windowTitle: 'DiskDeck',
    views: {
      overview: {
        title: 'Overview', sub: 'Storage at a glance',
        storage: 'Storage', liveActivity: 'Live Activity', lastSpeed: 'Last Speed Test',
        write: 'Write', read: 'Read',
        usedOf: 'used of', available: 'Available', combined: 'combined',
        today: 'Today 14:32', capacityDetails: 'Capacity Details',
        volumes: [
          { name: 'Macintosh HD', pct: 62, val: '320 GB / 512 GB' },
          { name: 'Samsung T7', pct: 22, val: '452 GB / 2 TB' },
          { name: 'Time Machine', pct: 87, val: '891 GB / 1 TB' },
        ],
      },
      liveio: {
        title: 'Live I/O', sub: 'Updated every second',
        read: 'Read', write: 'Write', iops: 'IOPS', trend: 'Last 60 seconds',
      },
      speedtest: {
        title: 'Sequential Read & Write', done: 'Done',
        write: 'Write', read: 'Read',
        willItWork: 'Will it work?',
        note: 'Sustained throughput measured with a temporary file, deleted afterwards.',
        prores: [
          { name: 'ProRes 422', rate: '≥ 220 MB/s', ok: true },
          { name: 'ProRes 422 HQ', rate: '≥ 330 MB/s', ok: true },
          { name: 'ProRes RAW', rate: '≥ 566 MB/s', ok: true },
        ],
      },
      volumes: {
        title: 'Volumes', sub: '4 mounted',
        cards: [
          { name: 'Macintosh HD', kind: 'Internal SSD · APFS', pct: 62, val: '320 GB used of 512 GB', icon: 'internal' },
          { name: 'Samsung T7', kind: 'External USB · exFAT', pct: 22, val: '452 GB used of 2 TB', icon: 'external' },
          { name: 'Time Machine', kind: 'External USB · APFS', pct: 87, val: '891 GB used of 1 TB', icon: 'external' },
          { name: 'USB Flash', kind: 'External USB · FAT32', pct: 19, val: '12 GB used of 64 GB', icon: 'external' },
        ],
      },
    },
  },
  hans: {
    windowTitle: 'DiskDeck',
    views: {
      overview: {
        title: '总览', sub: '存储状况一览',
        storage: '存储', liveActivity: '实时活动', lastSpeed: '最近测速',
        write: '写入', read: '读取',
        usedOf: '中已用', available: '剩余', combined: '总吞吐',
        today: '今天 14:32', capacityDetails: '容量明细',
        volumes: [
          { name: 'Macintosh HD', pct: 62, val: '320 GB / 512 GB' },
          { name: 'Samsung T7', pct: 22, val: '452 GB / 2 TB' },
          { name: 'Time Machine', pct: 87, val: '891 GB / 1 TB' },
        ],
      },
      liveio: {
        title: '实时 I/O', sub: '每秒更新',
        read: '读取', write: '写入', iops: 'IOPS', trend: '最近 60 秒',
      },
      speedtest: {
        title: '顺序读写', done: '完成',
        write: '写入', read: '读取',
        willItWork: '能跑得动吗？',
        note: '使用临时文件测量持续吞吐，测完自动删除。',
        prores: [
          { name: 'ProRes 422', rate: '≥ 220 MB/s', ok: true },
          { name: 'ProRes 422 HQ', rate: '≥ 330 MB/s', ok: true },
          { name: 'ProRes RAW', rate: '≥ 566 MB/s', ok: true },
        ],
      },
      volumes: {
        title: '卷', sub: '已挂载 4 个',
        cards: [
          { name: 'Macintosh HD', kind: '内置固态硬盘 · APFS', pct: 62, val: '512 GB 中已用 320 GB', icon: 'internal' },
          { name: 'Samsung T7', kind: '外接 USB · exFAT', pct: 22, val: '2 TB 中已用 452 GB', icon: 'external' },
          { name: 'Time Machine', kind: '外接 USB · APFS', pct: 87, val: '1 TB 中已用 891 GB', icon: 'external' },
          { name: 'USB Flash', kind: '外接 USB · FAT32', pct: 19, val: '64 GB 中已用 12 GB', icon: 'external' },
        ],
      },
    },
  },
  hant: {
    windowTitle: 'DiskDeck',
    views: {
      overview: {
        title: '總覽', sub: '儲存狀況一覽',
        storage: '儲存', liveActivity: '即時活動', lastSpeed: '最近測速',
        write: '寫入', read: '讀取',
        usedOf: '中已用', available: '剩餘', combined: '總吞吐',
        today: '今天 14:32', capacityDetails: '容量明細',
        volumes: [
          { name: 'Macintosh HD', pct: 62, val: '320 GB / 512 GB' },
          { name: 'Samsung T7', pct: 22, val: '452 GB / 2 TB' },
          { name: 'Time Machine', pct: 87, val: '891 GB / 1 TB' },
        ],
      },
      liveio: {
        title: '即時 I/O', sub: '每秒更新',
        read: '讀取', write: '寫入', iops: 'IOPS', trend: '最近 60 秒',
      },
      speedtest: {
        title: '順序讀寫', done: '完成',
        write: '寫入', read: '讀取',
        willItWork: '跑得動嗎？',
        note: '使用暫存檔案測量持續吞吐，測完自動刪除。',
        prores: [
          { name: 'ProRes 422', rate: '≥ 220 MB/s', ok: true },
          { name: 'ProRes 422 HQ', rate: '≥ 330 MB/s', ok: true },
          { name: 'ProRes RAW', rate: '≥ 566 MB/s', ok: true },
        ],
      },
      volumes: {
        title: '卷宗', sub: '已掛載 4 個',
        cards: [
          { name: 'Macintosh HD', kind: '內建固態硬碟 · APFS', pct: 62, val: '512 GB 中已用 320 GB', icon: 'internal' },
          { name: 'Samsung T7', kind: '外接 USB · exFAT', pct: 22, val: '2 TB 中已用 452 GB', icon: 'external' },
          { name: 'Time Machine', kind: '外接 USB · APFS', pct: 87, val: '1 TB 中已用 891 GB', icon: 'external' },
          { name: 'USB Flash', kind: '外接 USB · FAT32', pct: 19, val: '64 GB 中已用 12 GB', icon: 'external' },
        ],
      },
    },
  },
};

const RAIL_ICONS = [
  // 总览：仪表
  '<svg viewBox="0 0 24 24"><path d="M4.9 19a9 9 0 1 1 14.2 0"/><path d="M12 15.5 15.5 9.5"/><circle cx="12" cy="15.5" r="1.4"/></svg>',
  // 卷：内置硬盘
  '<svg viewBox="0 0 24 24"><rect x="4" y="5" width="16" height="14" rx="2"/><path d="M8 5v14M16 5v14M4 10h16M4 14h16"/></svg>',
  // 实时 I/O：波形
  '<svg viewBox="0 0 24 24"><path d="M3 12h3l2-6 4 12 3-9 2 3h4"/></svg>',
  // 顺序测速：速度计
  '<svg viewBox="0 0 24 24"><path d="M5.2 19a8 8 0 1 1 13.6 0"/><path d="M12 15l4-4.5"/><circle cx="12" cy="15" r="1.3"/></svg>',
  // 硬件：芯片
  '<svg viewBox="0 0 24 24"><rect x="7" y="7" width="10" height="10" rx="2"/><path d="M9 3v4M15 3v4M9 17v4M15 17v4M3 9h4M3 15h4M17 9h4M17 15h4"/></svg>',
];

const VIEW_INDEX = { overview: 0, volumes: 1, liveio: 2, speedtest: 3 };

function rail(active) {
  return RAIL_ICONS.map((icon, i) =>
    `<div class="ric${i === active ? ' on' : ''}">${icon}</div>`
  ).join('');
}

function escapeHtml(s) {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function sparkline(points, color, width = 300, height = 60, fill = false) {
  const step = width / (points.length - 1);
  const max = Math.max(...points);
  const min = Math.min(...points);
  const span = max - min || 1;
  const coords = points.map((v, i) => [i * step, height - ((v - min) / span) * (height - 6) - 3]);
  const d = coords.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ');
  if (!fill) {
    return `<svg viewBox="0 0 ${width} ${height}" preserveAspectRatio="none"><path d="${d}" fill="none" stroke="${color}" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round"/></svg>`;
  }
  const area = `${d} L${width},${height} L0,${height} Z`;
  const gid = 'sg' + Math.random().toString(36).slice(2, 8);
  return `<svg viewBox="0 0 ${width} ${height}" preserveAspectRatio="none"><defs><linearGradient id="${gid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${color}" stop-opacity="0.28"/><stop offset="1" stop-color="${color}" stop-opacity="0"/></linearGradient></defs><path d="${area}" fill="url(#${gid})"/><path d="${d}" fill="none" stroke="${color}" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round"/></svg>`;
}

const IO_POINTS = [18, 22, 20, 26, 24, 30, 28, 34, 31, 38, 36, 33, 40, 37, 44, 41, 47, 44, 40, 46, 42, 38, 43, 39, 35, 41, 37, 34, 38, 35];

const LIVE_READ = [42, 45, 44, 48, 46, 52, 50, 55, 53, 58, 56, 54, 60, 57, 63, 61, 66, 64, 60, 67, 64, 61, 58, 63, 60, 56, 62, 58, 55, 60];
const LIVE_WRITE = [22, 24, 23, 26, 25, 28, 27, 30, 29, 32, 31, 29, 33, 32, 35, 34, 31, 36, 34, 32, 35, 33, 30, 34, 32, 29, 33, 31, 28, 32];

function overview(v) {
  return `
    <div class="view-head"><div class="view-title">${v.title}</div><div class="view-sub">${v.sub}</div></div>
    <div class="cards3">
      <div class="card">
        <div class="card-label">${v.storage}</div>
        <div class="donut-row">
          <div class="donut" style="--p:62.5"><span>62%</span></div>
          <div class="dnum"><div class="big">320 GB</div><div class="small">512 GB ${v.usedOf}</div></div>
        </div>
        <div class="dmeta">${v.available} 192 GB</div>
      </div>
      <div class="card">
        <div class="card-label">${v.liveActivity}</div>
        <div class="spark-mini">${sparkline(IO_POINTS, 'var(--tint)', 260, 40, true)}</div>
        <div class="dmeta"><b>1.2 GB/s</b> ${v.combined}</div>
      </div>
      <div class="card">
        <div class="card-label">${v.lastSpeed}</div>
        <div class="ls">
          <div class="lsrow"><span>${v.write}</span><b>2.85 GB/s</b></div>
          <div class="lsrow"><span>${v.read}</span><b>3.12 GB/s</b></div>
        </div>
        <div class="dmeta">${v.today}</div>
      </div>
    </div>
    <div class="card cap">
      <div class="card-label">${v.capacityDetails}</div>
      <div class="crows">
        ${v.volumes.map(vol => `
          <div class="crow">
            <div class="cname">${escapeHtml(vol.name)}</div>
            <div class="cbar"><i style="width:${vol.pct}%"></i></div>
            <div class="cval">${vol.val}</div>
          </div>`).join('')}
      </div>
    </div>`;
}

function liveio(v) {
  return `
    <div class="view-head"><div class="view-title">${v.title}</div><div class="view-sub">${v.sub}</div></div>
    <div class="cards2">
      <div class="card metric read">
        <div class="mhead"><span class="dot"></span><span class="card-label">${v.read}</span></div>
        <div class="mnum">1.80<small>GB/s</small></div>
        <div class="dmeta">12.4 K ${v.iops}</div>
      </div>
      <div class="card metric write">
        <div class="mhead"><span class="dot"></span><span class="card-label">${v.write}</span></div>
        <div class="mnum">940<small>MB/s</small></div>
        <div class="dmeta">8.1 K ${v.iops}</div>
      </div>
    </div>
    <div class="card spark-big">
      <div class="card-label">${v.trend}</div>
      <div class="spark-mini" style="flex:1;height:auto;margin-top:8px;position:relative">
        ${sparkline(LIVE_READ, '#30d158', 460, 130)}
        <div style="position:absolute;inset:0">${sparkline(LIVE_WRITE, '#ff9f0a', 460, 130)}</div>
      </div>
      <div class="legend"><span><i style="background:#30d158"></i>${v.read}</span><span><i style="background:#ff9f0a"></i>${v.write}</span></div>
    </div>`;
}

const GAUGE_C = 2 * Math.PI * 42; // r=42 in a 100 viewBox

function gauge(kind, label, value, scale, unit) {
  const frac = Math.min(1, value / scale);
  const dash = (GAUGE_C * frac).toFixed(1);
  const shown = value >= 10 ? value.toFixed(value >= 100 ? 0 : 1) : value.toFixed(2);
  return `
    <div class="gauge ${kind}">
      <div class="ring">
        <svg viewBox="0 0 100 100">
          <circle class="track" cx="50" cy="50" r="42"/>
          <circle class="arc" cx="50" cy="50" r="42" stroke-dasharray="${dash} ${GAUGE_C.toFixed(1)}"/>
        </svg>
        <div class="num"><div class="gn">${shown}</div><div class="gu">${unit}</div></div>
      </div>
      <div class="glabel">${label}</div>
      <div class="gscale">0 – ${scale.toFixed(1)} ${unit}</div>
    </div>`;
}

function speedtest(v) {
  return `
    <div class="view-head"><div class="view-title">${v.title}</div><div class="view-sub"></div><span class="tag">${v.done}</span></div>
    <div class="gauges">
      ${gauge('write', v.write, 2.85, 3.5, 'GB/s')}
      ${gauge('read', v.read, 3.12, 3.5, 'GB/s')}
    </div>
    <div class="card prores">
      <div class="card-label">${v.willItWork}</div>
      <div class="prows">
        ${v.prores.map(p => `
          <div class="prow">
            <svg class="ok" viewBox="0 0 24 24"><path d="M20 6 9 17l-5-5" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>
            <span class="pname">${escapeHtml(p.name)}</span>
            <span class="prate">${p.rate}</span>
          </div>`).join('')}
      </div>
    </div>
    <div class="note">${v.note}</div>`;
}

const VOLUME_ICONS = {
  internal: '<svg viewBox="0 0 24 24"><rect x="4" y="5" width="16" height="14" rx="2"/><path d="M8 5v14M16 5v14M4 10h16M4 14h16"/></svg>',
  external: '<svg viewBox="0 0 24 24"><rect x="4" y="7" width="16" height="13" rx="2"/><path d="M9 7V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v3M8 12h8M8 16h5"/></svg>',
};

function volumes(v) {
  return `
    <div class="view-head"><div class="view-title">${v.title}</div><div class="view-sub">${v.sub}</div></div>
    <div class="vgrid">
      ${v.cards.map(c => `
        <div class="card vcard">
          <div class="vhead">
            <div class="vico">${VOLUME_ICONS[c.icon]}</div>
            <div><div class="vname">${escapeHtml(c.name)}</div><div class="vkind">${escapeHtml(c.kind)}</div></div>
          </div>
          <div class="cbar"><i style="width:${c.pct}%"></i></div>
          <div class="vmeta"><span>${c.pct}%</span><b>${escapeHtml(c.val)}</b></div>
        </div>`).join('')}
    </div>`;
}

const RENDERERS = { overview, liveio, speedtest, volumes };

function renderPoster({ lang, view }) {
  const pack = PACKS[lang];
  const v = pack.views[view];
  const html = `
    <div class="win-chrome">
      <span class="tl red"></span><span class="tl yellow"></span><span class="tl green"></span>
      <span class="win-title">${escapeHtml(pack.windowTitle)}</span>
    </div>
    <div class="win-body">
      <div class="rail">${rail(VIEW_INDEX[view])}</div>
      <div class="content">${RENDERERS[view](v, pack)}</div>
    </div>`;
  document.getElementById('screen').innerHTML = html;
}
