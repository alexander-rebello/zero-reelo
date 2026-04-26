//
//  script.js
//  ZeroReelo
//
//  Created by Alexander Rebello on 26.04.26.
//

// Remove the Reels tab from navigation
function removeTab(tabTitle) {
    const titles = Array.from(document.querySelectorAll('svg title'));
    const reelsTitle = titles.find(t => t.textContent === tabTitle);
    if (!reelsTitle) return;

    let currentNode = reelsTitle.parentElement;
    while (currentNode.parentElement) {
        const parent = currentNode.parentElement;
        if (parent.childElementCount > 2) {
            try {
                currentNode.remove();
            } catch (e) {
                // ignore
            }
            break;
        }
        currentNode = parent;
    }
}

// Disable fullscreen on videos
function tryDisableFullscreen() {
    const videos = Array.from(document.querySelectorAll('video'));
    videos.forEach(v => {
        try {
            v.setAttribute('controlsList', (v.getAttribute('controlsList') || '') + ' nofullscreen');
        } catch (e) {
            // ignore
        }
    });
}

// Remove suggested reels (when scrolling within a reshared reel from messages)
function removeSuggestedReels() {
    const suggestedReels = document.querySelectorAll('[data-reel-type="suggested"]');
    suggestedReels.forEach(reel => {
        try {
            // Find the parent div that contains the reel and remove it
            let parent = reel.closest('div');
            if (parent && parent.parentElement) {
                parent.parentElement.remove();
                console.log('Removed suggested reel');
            }
        } catch (e) {
            // ignore
        }
    });
}

// Add CSS to hide fullscreen button
const style = document.createElement('style');
style.innerHTML = 'video::-webkit-media-controls-fullscreen-button { display: none !important; }';
document.head.appendChild(style);

// Run initial cleanups
removeTab("Reels");
tryDisableFullscreen();
removeSuggestedReels();

// Watch for UI changes to keep everything cleaned
const observer = new MutationObserver(() => {
    removeTab("Reels");
    tryDisableFullscreen();
    removeSuggestedReels();
});
observer.observe(document.body, { childList: true, subtree: true });

// Remove content from Explore page
function removeExploreContent() {
    if (!window.location.pathname.includes('/explore')) return;

    const targetElement = document.querySelector('main > div');
    if (targetElement) {
        targetElement.remove();
        console.log('Successfully removed main content on /explore');
    }
}

removeExploreContent();
