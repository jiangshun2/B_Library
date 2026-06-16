function ajaxGet(url, data, success, error) {
    const xhr = new XMLHttpRequest();
    const params = buildQueryString(data);
    const fullUrl = params ? url + '?' + params : url;
    
    xhr.open('GET', fullUrl, true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4) {
            if (xhr.status === 200) {
                try {
                    const response = JSON.parse(xhr.responseText);
                    if (success) success(response);
                } catch (e) {
                    if (error) error();
                }
            } else if (xhr.status === 401) {
                window.location.href = 'login.jsp';
            } else {
                if (error) error();
            }
        }
    };
    
    xhr.send(null);
}

function ajaxPost(url, data, success, error) {
    const xhr = new XMLHttpRequest();
    const params = buildQueryString(data);
    
    xhr.open('POST', url, true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4) {
            if (xhr.status === 200) {
                try {
                    const response = JSON.parse(xhr.responseText);
                    if (success) success(response);
                } catch (e) {
                    if (error) error();
                }
            } else if (xhr.status === 401) {
                window.location.href = 'login.jsp';
            } else {
                if (error) error();
            }
        }
    };
    
    xhr.send(params);
}

function buildQueryString(data) {
    if (!data) return '';
    const params = [];
    for (const key in data) {
        if (data.hasOwnProperty(key)) {
            params.push(encodeURIComponent(key) + '=' + encodeURIComponent(data[key]));
        }
    }
    return params.join('&');
}

function showMessage(message, success) {
    const messageBox = document.getElementById('messageBox');
    const messageText = document.getElementById('messageText');

    if (!messageBox || !messageText) return;

    messageText.textContent = message;
    messageBox.className = 'message-box msg-show ' + (success ? 'success' : 'error');

    setTimeout(function() {
        messageBox.classList.remove('msg-show');
        messageBox.classList.add('msg-hide');
        messageBox.addEventListener('animationend', function handler() {
            messageBox.removeEventListener('animationend', handler);
            messageBox.style.display = 'none';
            messageBox.classList.remove('msg-hide');
            messageBox.className = 'message-box';
        });
    }, 3000);
}
