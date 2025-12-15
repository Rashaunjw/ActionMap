// Event handlers for hover, mouseleave & mousemove & on-click
// The page must define a `#actionmap-info-box` div with `.d-none`
exports.handleMapMouseEvents = (jQueryTargets, hoverHtmlProvider, clickCallback) => {
  const infoBox = $('#actionmap-info-box');

  // Pointer Enter is used to handle touch screen support AND hover
  jQueryTargets.on('pointerenter', (e) => {
    const html = hoverHtmlProvider($(e.currentTarget));
    infoBox.html(html);
    infoBox.css('display', 'block');
    infoBox.css('opacity', '1');
    infoBox.css('visibility', 'visible');
  });

  // Also handle mouseenter to ensure it works consistently
  jQueryTargets.on('mouseenter', (e) => {
    const html = hoverHtmlProvider($(e.currentTarget));
    infoBox.html(html);
    infoBox.css('display', 'block');
    infoBox.css('opacity', '1');
    infoBox.css('visibility', 'visible');
  });

  // Focus is used when a keyboard user tabs through the map.
  jQueryTargets.on('focus', (e) => {
    const elem = $(e.currentTarget);
    infoBox.html(hoverHtmlProvider(elem));
    infoBox.css('display', 'block');
    // Position near the focused element instead of cursor
    const offset = elem.offset();
    infoBox.css('top', offset.top - infoBox.height() - 10);
    infoBox.css('left', offset.left + elem.width() / 2 - infoBox.width() / 2);
  });

  // Track if mouse is over any state - keep box visible as long as we're over any state
  let isOverState = false;
  let hideTimeout = null;
  
  // Mark that we're over a state when entering - always show box
  jQueryTargets.on('mouseenter', () => {
    isOverState = true;
    // Clear any pending hide timeout
    if (hideTimeout) {
      clearTimeout(hideTimeout);
      hideTimeout = null;
    }
  });
  
  // Don't hide immediately on mouseleave - check if we're moving to another state
  jQueryTargets.on('mouseleave', (e) => {
    // Check if mouse is moving to another state element
    const relatedTarget = e.relatedTarget;
    const isMovingToState = relatedTarget && (
      $(relatedTarget).hasClass('actionmap-view-region') ||
      $(relatedTarget).closest('.actionmap-view-region').length > 0
    );
    
    if (isMovingToState) {
      // Moving to another state, keep box visible
      return;
    }
    
    // Mark that we're leaving a state
    isOverState = false;
    
    // Only hide after a delay, giving time to enter another state
    if (hideTimeout) {
      clearTimeout(hideTimeout);
    }
    hideTimeout = setTimeout(() => {
      // Double check we're still not over a state
      if (!isOverState && !$('.actionmap-view-region:hover').length) {
        infoBox.css('display', 'none');
        infoBox.css('opacity', '0');
        infoBox.css('visibility', 'hidden');
      }
      hideTimeout = null;
    }, 150);
  });
  
  jQueryTargets.on('blur', () => {
    infoBox.css('display', 'none');
    infoBox.css('opacity', '0');
    infoBox.css('visibility', 'hidden');
  });

  // Update info box position on mouse move, but only if it's visible
  $(document).on('mousemove', (e) => {
    if (infoBox.css('display') === 'block' || infoBox.css('display') === 'inline-block') {
      infoBox.css('top', `${e.pageY - infoBox.outerHeight() - 15}px`);
      infoBox.css('left', `${e.pageX - infoBox.outerWidth() / 2}px`);
    }
  });

  jQueryTargets.click((e) => {
    clickCallback($(e.currentTarget));
  });

  // Allow the click handler to be triggered via a keyboard.
  jQueryTargets.on('keydown', (e) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      clickCallback($(e.currentTarget));
    }
  });
};

exports.zeroPad = (number, numZeros) => {
  let s = String(number);
  while (s.length < (numZeros || 1)) { s = `0${s}`; }
  return s;
};
