// Torrential Safari Extension — Content Script
// Detects magnet links and .torrent file links on web pages

(function() {
    'use strict';

    function isMagnetLink(href) {
        return href && href.startsWith('magnet:');
    }

    function isTorrentLink(href) {
        return href && (href.endsWith('.torrent') || href.includes('.torrent?'));
    }

    function sendToExtension(url, filename) {
        browser.runtime.sendMessage({
            action: 'downloadDetected',
            url: url,
            filename: filename || ''
        });
    }

    // Intercept clicks on magnet/torrent links
    document.addEventListener('click', function(event) {
        const link = event.target.closest('a');
        if (!link || !link.href) return;

        if (isMagnetLink(link.href) || isTorrentLink(link.href)) {
            event.preventDefault();
            sendToExtension(link.href, link.textContent.trim());
        }
    }, true);

    // Also scan page for magnet links to add visual indicators
    document.addEventListener('DOMContentLoaded', function() {
        const links = document.querySelectorAll('a[href]');
        links.forEach(function(link) {
            if (isMagnetLink(link.href) || isTorrentLink(link.href)) {
                link.title = 'Send to Torrential';
                link.style.borderBottom = '2px dotted #007AFF';
            }
        });
    });
})();
