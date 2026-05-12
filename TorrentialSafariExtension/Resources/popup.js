document.getElementById('add').addEventListener('click', function() {
    const uri = document.getElementById('uri').value.trim();
    if (!uri) return;

    const status = document.getElementById('status');
    status.textContent = 'Sending...';

    browser.runtime.sendNativeMessage('com.stuwang.Torrential', {
        action: 'addDownload',
        url: uri
    }).then(function(response) {
        status.textContent = 'Sent to Torrential!';
        status.style.color = '#30D158';
        document.getElementById('uri').value = '';
    }).catch(function(error) {
        status.textContent = 'Error: ' + error.message;
        status.style.color = '#FF453A';
    });
});
