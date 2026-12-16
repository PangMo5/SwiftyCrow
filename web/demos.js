// SPDX-FileCopyrightText: 2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only
(() => {
  const videos = [...document.querySelectorAll('video')];
  function pauseOthers(current) {
    for (const video of videos) {
      if (video !== current && !video.paused) video.pause();
    }
  }
  function playVideo(video) {
    // Pause the old player before queuing another play event. A rapid switch
    // can otherwise leave the two queued handlers pausing each other.
    pauseOthers(video);
    return video.play();
  }
  videos.forEach(video => video.addEventListener('play', () => {
    if (!video.paused) pauseOthers(video);
  }));

  const tour = document.querySelector('#tour-video');
  const playButton = document.querySelector('.tour-play');
  if (tour && playButton) {
    const sync = () => {
      const paused = tour.paused || tour.ended;
      playButton.querySelector('.play-label').hidden = !paused;
      playButton.querySelector('.pause-label').hidden = paused;
      playButton.classList.toggle('playing', !paused);
    };
    // Leave the translated notice on the right of the poster unobstructed.
    // Restore native controls for seeking, replay and fullscreen on first play.
    const cover = document.createElement('button');
    cover.type = 'button';
    cover.className = 'tour-start';
    cover.setAttribute('aria-controls', tour.id);
    cover.setAttribute('aria-label', playButton.querySelector('.play-label').textContent);
    cover.setAttribute('aria-describedby', tour.getAttribute('aria-describedby'));
    const showControls = () => {
      tour.controls = true;
      if (document.activeElement === cover) tour.focus({preventScroll:true});
      cover.remove();
    };
    tour.addEventListener('play', showControls, {once:true});
    tour.addEventListener('error', showControls, {once:true});
    cover.addEventListener('click', () => playButton.click());
    tour.after(cover);
    tour.controls = false;
    playButton.hidden = false;
    playButton.addEventListener('click', () => {
      if (tour.paused) playVideo(tour).catch(() => { showControls(); sync(); });
      else tour.pause();
    });
    for (const event of ['play', 'pause', 'ended']) tour.addEventListener(event, sync);
  }
  const collections = [];
  document.querySelectorAll('.demo-gallery').forEach(gallery => {
    const slides = [...gallery.querySelectorAll('.demo-slide')];
    const tabs = [...gallery.querySelectorAll('.demo-tab')];
    const count = gallery.querySelector('.demo-count');
    const tablist = gallery.querySelector('.demo-tabs');
    const narrow = matchMedia('(max-width: 900px)');
    const orient = () => tablist.setAttribute('aria-orientation', narrow.matches ? 'horizontal' : 'vertical');
    orient();
    narrow.addEventListener('change', orient);
    const previous = gallery.querySelector('.demo-prev');
    const next = gallery.querySelector('.demo-next');
    let selected = 0;
    function select(index, {play = false, focus = false, updateURL = false} = {}) {
      selected = Math.max(0, Math.min(index, slides.length - 1));
      slides.forEach((slide, i) => {
        const active = i === selected;
        slide.hidden = !active;
        slide.setAttribute('role', 'tabpanel');
        tabs[i].setAttribute('aria-selected', String(active));
        tabs[i].tabIndex = active ? 0 : -1;
        if (!active) slide.querySelector('video').pause();
      });
      const panelOffset = slides[selected].getBoundingClientRect().top - gallery.getBoundingClientRect().top;
      slides[selected].style.scrollMarginTop = `${72 + Math.max(0, panelOffset)}px`;
      count.textContent = `${selected + 1} / ${slides.length}`;
      previous.disabled = selected === 0;
      next.disabled = selected === slides.length - 1;
      if (focus) tabs[selected].focus({preventScroll:true});
      if (focus || updateURL) tabs[selected].scrollIntoView({block:'nearest', inline:'nearest'});
      const hash = '#' + slides[selected].id;
      if (updateURL && location.hash !== hash) history.replaceState(null, '', hash);
      if (play) {
        gallery.scrollIntoView({block:'start'});
        const requested = selected;
        playVideo(slides[requested].querySelector('video')).catch(error => {
          if (requested !== selected || error.name === 'AbortError') return;
          count.textContent = `${selected + 1} / ${slides.length} · ${gallery.dataset.playHint}`;
        });
      }
    }
    tabs.forEach((tab, index) => {
      tab.addEventListener('click', () => select(index, {play:true, updateURL:true}));
      tab.addEventListener('keydown', event => {
        if (event.metaKey || event.altKey || event.ctrlKey) return;
        const target = {ArrowLeft:selected-1, ArrowUp:selected-1, ArrowRight:selected+1, ArrowDown:selected+1, Home:0, End:slides.length-1}[event.key];
        if (target !== undefined) { event.preventDefault(); select(target, {focus:true, updateURL:true}); }
      });
    });
    previous.addEventListener('click', () => select(selected-1, {play:!slides[selected].querySelector('video').paused, updateURL:true}));
    next.addEventListener('click', () => select(selected+1, {play:!slides[selected].querySelector('video').paused, updateURL:true}));
    gallery.classList.add('demo-gallery-ready');
    collections.push({slides, select});
    select(0);
  });
  function reveal() {
    const id = location.hash.slice(1);
    collections.forEach(({slides, select}) => {
      const index = slides.findIndex(slide => slide.id === id);
      if (index >= 0) {
        select(index);
        requestAnimationFrame(() => {
          if (location.hash.slice(1) !== id) return;
          document.getElementById(slides[index].getAttribute('aria-labelledby')).scrollIntoView({block:'nearest', inline:'nearest', behavior:'instant'});
          slides[index].closest('.demo-gallery').scrollIntoView({block:'start', behavior:'instant'});
        });
      }
    });
  }
  reveal();
  addEventListener('hashchange', reveal);
  addEventListener('load', reveal, {once:true});
})();
