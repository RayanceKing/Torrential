// Torrential Safari Extension — Background Script

browser.runtime.onMessage.addListener(function(message, sender, sendResponse) {
    if (message.action === 'downloadDetected') {
        // Forward to native app via native messaging
        browser.runtime.sendNativeMessage('com.stuwang.Torrential', {
            action: 'addDownload',
            url: message.url,
            filename: message.filename
        }).then(function(response) {
            console.log('Torrential response:', response);
        }).catch(function(error) {
            console.error('Torrential native messaging error:', error);
        });
    }
});
