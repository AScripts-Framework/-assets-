let isRadioOpen = false;
let currentFrequency = 0;
let isConnected = false;
let inputBuffer = '';

// NUI Message Handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'openRadio':
            openRadio(data.channel, data.volume, data.enabled);
            break;
        case 'connected':
            onConnected(data.frequency, data.activeUsers);
            break;
        case 'disconnected':
            onDisconnected();
            break;
        case 'connectionFailed':
            onConnectionFailed(data.message);
            break;
        case 'updateUsers':
            updateActiveUsers(data.users);
            break;
    }
});

// ESC Key Handler
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && isRadioOpen) {
        closeRadio();
    }
});

// Open Radio
function openRadio(channel, volume, enabled) {
    document.getElementById('radioContainer').style.display = 'block';
    
    currentFrequency = channel || 0;
    isConnected = enabled || false;
    
    updateDisplay();
    document.getElementById('volumeSlider').value = volume;
    document.getElementById('volumeValue').textContent = volume;
    
    updateLED(isConnected);
    updatePowerButton(isConnected);
    
    if (isConnected) {
        document.getElementById('activeUsers').style.display = 'block';
    }
    
    isRadioOpen = true;
}

// Close Radio
function closeRadio() {
    document.getElementById('radioContainer').style.display = 'none';
    document.getElementById('activeUsers').style.display = 'none';
    isRadioOpen = false;
    inputBuffer = '';
    
    fetch(`https://${GetParentResourceName()}/closeRadio`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Update Display
function updateDisplay() {
    const display = document.getElementById('frequencyDisplay');
    
    if (inputBuffer) {
        // Show input buffer while typing
        display.textContent = inputBuffer.padEnd(5, '-');
    } else if (currentFrequency > 0) {
        display.textContent = currentFrequency.toFixed(1);
    } else {
        display.textContent = '---.-';
    }
}

// Update LED
function updateLED(active) {
    const led = document.getElementById('ledIndicator');
    if (active) {
        led.classList.add('active');
    } else {
        led.classList.remove('active');
    }
}

// Update Power Button
function updatePowerButton(active) {
    const powerBtn = document.getElementById('powerBtn');
    if (active) {
        powerBtn.classList.add('active');
    } else {
        powerBtn.classList.remove('active');
    }
}

// Number Pad
document.querySelectorAll('.num-btn').forEach(btn => {
    btn.addEventListener('click', function() {
        const num = this.getAttribute('data-num');
        
        if (num === 'C') {
            // Clear
            inputBuffer = '';
            updateDisplay();
        } else if (num === 'E') {
            // Enter - Connect to frequency
            if (inputBuffer) {
                const freq = parseFloat(inputBuffer);
                if (!isNaN(freq) && freq >= 1.0 && freq <= 300.0) {
                    fetch(`https://${GetParentResourceName()}/connectFrequency`, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ frequency: freq })
                    });
                    inputBuffer = '';
                }
            }
        } else {
            // Add number to buffer
            if (inputBuffer.length < 5) {
                inputBuffer += num;
                updateDisplay();
            }
        }
    });
});

// Increase/Decrease Frequency
document.getElementById('increaseBtn').addEventListener('click', function() {
    if (currentFrequency < 300.0) {
        currentFrequency = Math.round((currentFrequency + 0.1) * 10) / 10;
        if (isConnected) {
            fetch(`https://${GetParentResourceName()}/connectFrequency`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ frequency: currentFrequency })
            });
        }
        updateDisplay();
    }
});

document.getElementById('decreaseBtn').addEventListener('click', function() {
    if (currentFrequency > 1.0) {
        currentFrequency = Math.round((currentFrequency - 0.1) * 10) / 10;
        if (isConnected) {
            fetch(`https://${GetParentResourceName()}/connectFrequency`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ frequency: currentFrequency })
            });
        }
        updateDisplay();
    }
});

// Power Button
document.getElementById('powerBtn').addEventListener('click', function() {
    if (isConnected) {
        // Disconnect
        fetch(`https://${GetParentResourceName()}/disconnectRadio`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
    } else {
        // Connect to current frequency or buffer
        let freq = currentFrequency;
        if (inputBuffer) {
            freq = parseFloat(inputBuffer);
        }
        
        if (freq >= 1.0 && freq <= 300.0) {
            fetch(`https://${GetParentResourceName()}/connectFrequency`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ frequency: freq })
            });
            inputBuffer = '';
        }
    }
});

// Volume control
document.getElementById('volumeSlider').addEventListener('input', function(e) {
    const volume = parseInt(e.target.value);
    document.getElementById('volumeValue').textContent = volume;
    
    fetch(`https://${GetParentResourceName()}/setVolume`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ volume: volume })
    });
});

// On connected
function onConnected(frequency, activeUsers) {
    currentFrequency = frequency;
    isConnected = true;
    inputBuffer = '';
    
    updateDisplay();
    updateLED(true);
    updatePowerButton(true);
    
    document.getElementById('activeUsers').style.display = 'block';
    updateActiveUsers(activeUsers || []);
}

// On disconnected
function onDisconnected() {
    isConnected = false;
    
    updateLED(false);
    updatePowerButton(false);
    
    document.getElementById('activeUsers').style.display = 'none';
}

// On connection failed
function onConnectionFailed(message) {
    inputBuffer = '';
    updateDisplay();
}

// Update active users list
function updateActiveUsers(users) {
    const usersList = document.getElementById('usersList');
    usersList.innerHTML = '';
    
    if (!users || users.length === 0) {
        usersList.innerHTML = '<div class="no-users">No users</div>';
        return;
    }
    
    users.forEach(user => {
        const userItem = document.createElement('div');
        userItem.className = 'user-item';
        
        const initials = user.name.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase();
        
        userItem.innerHTML = `
            <div class="user-avatar">${initials}</div>
            <div class="user-info">
                <div class="user-name">${user.name}</div>
                <div class="user-job">${user.job}</div>
            </div>
        `;
        
        usersList.appendChild(userItem);
    });
}

// Helper function
function GetParentResourceName() {
    return 'as-radio';
}
