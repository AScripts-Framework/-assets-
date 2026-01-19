// ========================================
// AS Phone - iPhone 17 Pro Max Script
// ========================================

let currentApp = null;
let phoneNumber = '';
let battery = 100;
let isCharging = false;
let messages = [];
let contacts = [];
let notes = [];
let isLoggedIn = false;
let userEmail = '';
let userPIN = '';
let emails = [];

// Demo mode detection
const isDemoMode = !window.location.href.includes('://nui-');

// Mock data for demo
const mockMessages = [
    { id: 1, sender: 'John Doe', number: '555-0123', message: 'Hey! What\'s up?', timestamp: Date.now() - 3600000, read: false },
    { id: 2, sender: 'Jane Smith', number: '555-0456', message: 'Meeting at 3 PM today', timestamp: Date.now() - 7200000, read: true },
    { id: 3, sender: 'Police', number: '911', message: 'Emergency alert test', timestamp: Date.now() - 86400000, read: true }
];

const mockContacts = [
    { id: 1, name: 'John Doe', number: '555-0123', favorite: true },
    { id: 2, name: 'Jane Smith', number: '555-0456', favorite: false },
    { id: 3, name: 'Emergency Services', number: '911', favorite: true },
    { id: 4, name: 'Police', number: '911', favorite: true }
];

const mockNotes = [
    { id: 1, title: 'Shopping List', content: '- Milk\n- Bread\n- Eggs\n- Coffee', timestamp: Date.now() - 3600000 },
    { id: 2, title: 'Meeting Notes', content: 'Important meeting points:\n1. Project deadline\n2. Budget review\n3. Team assignments', timestamp: Date.now() - 7200000 },
    { id: 3, title: 'Ideas', content: 'Random thoughts and ideas...', timestamp: Date.now() - 86400000 }
];

const mockEmails = [
    { id: 1, sender: 'welcome@mail.com', subject: 'Welcome to Mail!', preview: 'Thanks for signing up...', time: '10:30 AM', read: false },
    { id: 2, sender: 'notifications@system.com', subject: 'New Features Available', preview: 'Check out the latest updates...', time: 'Yesterday', read: true },
    { id: 3, sender: 'support@help.com', subject: 'Your Account Info', preview: 'Here is your account information...', time: '2 days ago', read: true }
];

if (isDemoMode) {
    messages = mockMessages;
    contacts = mockContacts;
    notes = mockNotes;
    emails = mockEmails;
    console.log('📱 DEMO MODE ACTIVE - iPhone 17 Pro Max');
    
    // Check if PIN is set up
    setTimeout(() => {
        const storedPIN = localStorage.getItem('phone_pin');
        if (!storedPIN) {
            // Show PIN setup
            document.getElementById('pin-setup').classList.remove('hidden');
        } else {
            // Show PIN unlock
            document.getElementById('pin-setup').classList.add('hidden');
            document.getElementById('pin-unlock').classList.remove('hidden');
        }
    }, 100);
}

// ========================================
// PIN Setup and Unlock Functions
// ========================================

function setupPIN() {
    const pin = document.getElementById('pin-setup-input').value;
    const confirm = document.getElementById('pin-setup-confirm').value;

    if (!pin || pin.length < 4) {
        alert('PIN must be at least 4 digits');
        return;
    }

    if (pin !== confirm) {
        alert('PINs do not match');
        return;
    }

    // Generate phone number on first setup
    if (!localStorage.getItem('phone_number')) {
        const phoneNum = '555-' + Math.floor(1000 + Math.random() * 9000);
        localStorage.setItem('phone_number', phoneNum);
        phoneNumber = phoneNum;
        alert('Your new phone number is: ' + phoneNum);
    }

    // Save PIN to localStorage
    localStorage.setItem('phone_pin', pin);
    userPIN = pin;

    // Hide PIN setup and show PIN unlock
    document.getElementById('pin-setup').classList.add('hidden');
    document.getElementById('pin-unlock').classList.remove('hidden');
}

function unlockDevice() {
    const input = document.getElementById('pin-unlock-input').value;
    const storedPIN = localStorage.getItem('phone_pin');

    if (!input) {
        alert('Please enter your PIN');
        return;
    }

    if (input !== storedPIN) {
        alert('Incorrect PIN');
        document.getElementById('pin-unlock-input').value = '';
        return;
    }

    // Unlock successful
    document.getElementById('pin-unlock').classList.add('hidden');
    document.getElementById('lock-screen').classList.remove('hidden');
}

if (isDemoMode) {
    messages = mockMessages;
    contacts = mockContacts;
    notes = mockNotes;
    emails = mockEmails;
    console.log('📱 DEMO MODE ACTIVE - iPhone 17 Pro Max');
}

// ========================================
// Email Authentication Functions
// ========================================

function showLoginScreen() {
    document.getElementById('email-login').classList.remove('hidden');
    document.getElementById('email-create').classList.add('hidden');
}

function showCreateAccount() {
    document.getElementById('email-login').classList.add('hidden');
    document.getElementById('email-create').classList.remove('hidden');
}

function loginEmail() {
    const email = document.getElementById('login-email').value;
    const password = document.getElementById('login-password').value;

    if (!email || !password) {
        alert('Please enter email and password');
        return;
    }

    // Simulate login
    userEmail = email;
    isLoggedIn = true;

    // Hide auth screens and show inbox
    document.getElementById('email-login').classList.add('hidden');
    document.getElementById('email-inbox').classList.remove('hidden');

    // Load emails
    loadEmails();

    console.log('Logged in:', email);
}

function createEmailAccount() {
    const name = document.getElementById('create-name').value;
    const email = document.getElementById('create-email').value;
    const password = document.getElementById('create-password').value;
    const confirm = document.getElementById('create-confirm').value;

    if (!name || !email || !password || !confirm) {
        alert('Please fill all fields');
        return;
    }

    if (password !== confirm) {
        alert('Passwords do not match');
        return;
    }

    // Simulate account creation
    userEmail = email;
    isLoggedIn = true;

    // Hide auth screens and show inbox
    document.getElementById('email-create').classList.add('hidden');
    document.getElementById('email-inbox').classList.remove('hidden');

    // Load emails
    loadEmails();

    console.log('Account created:', email);
}

function loadEmails() {
    const emailList = document.getElementById('email-list');
    if (!emailList) return;

    emailList.innerHTML = '';
    
    emails.forEach(email => {
        const emailDiv = document.createElement('div');
        emailDiv.className = 'email-item';
        emailDiv.innerHTML = `
            <div class="email-item-header">
                <span class="email-sender">${email.sender}</span>
                <span class="email-time">${email.time}</span>
            </div>
            <div class="email-subject">${email.subject}</div>
            <div class="email-preview">${email.preview}</div>
        `;
        emailList.appendChild(emailDiv);
    });
}

function composeEmail() {
    alert('Compose email feature - Coming soon!');
}

if (isDemoMode) {
    messages = mockMessages;
    contacts = mockContacts;
    notes = mockNotes;
    console.log('📱 DEMO MODE ACTIVE - iPhone 17 Pro Max');
}

// ========================================
// App Management
// ========================================

function openApp(appName) {
    const appScreen = document.getElementById(`${appName}-screen`);
    if (!appScreen) {
        console.warn(`App screen not found: ${appName}`);
        return;
    }

    currentApp = appName;
    appScreen.classList.add('active');

    // Load app data
    if (appName === 'messages') {
        loadMessages();
    } else if (appName === 'contacts') {
        loadContacts();
    } else if (appName === 'notes') {
        loadNotes();
    }

    // Animate dynamic island
    animateDynamicIsland(appName);
}

function closeApp() {
    if (!currentApp) return;

    const appScreen = document.getElementById(`${currentApp}-screen`);
    if (appScreen) {
        appScreen.classList.remove('active');
    }

    currentApp = null;
}

function animateDynamicIsland(type) {
    const island = document.getElementById('dynamic-island');
    const content = document.getElementById('island-content');

    island.classList.add('expanded');

    setTimeout(() => {
        island.classList.remove('expanded');
    }, 2000);
}

// ========================================
// Phone App
// ========================================

function inputKey(key) {
    phoneNumber += key;
    document.getElementById('phone-number').value = phoneNumber;
}

function backspace() {
    phoneNumber = phoneNumber.slice(0, -1);
    document.getElementById('phone-number').value = phoneNumber;
}

function makeCall() {
    if (!phoneNumber) return;

    if (isDemoMode) {
        console.log('📞 Demo: Making call to', phoneNumber);
        showDynamicIslandNotification('call', {
            name: contacts.find(c => c.number === phoneNumber)?.name || phoneNumber,
            number: phoneNumber
        });
        showNotification('Phone', `Calling ${phoneNumber}...`, 'info');
        return;
    }

    fetch(`https://${GetParentResourceName()}/makeCall`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ number: phoneNumber })
    });

    phoneNumber = '';
    document.getElementById('phone-number').value = '';
}

// ========================================
// Messages App
// ========================================

function loadMessages() {
    const messagesList = document.getElementById('messages-list');
    messagesList.innerHTML = '';

    if (messages.length === 0) {
        messagesList.innerHTML = '<div style="text-align:center;padding:40px;color:#666;">No messages</div>';
        return;
    }

    messages.forEach(msg => {
        const msgElement = document.createElement('div');
        msgElement.className = 'message-item';
        msgElement.innerHTML = `
            <div style="display:flex;justify-content:space-between;margin-bottom:8px;">
                <strong style="color:#fff;">${msg.sender}</strong>
                <span style="color:#666;font-size:12px;">${formatTime(msg.timestamp)}</span>
            </div>
            <div style="color:#ccc;font-size:14px;">${msg.message}</div>
            ${!msg.read ? '<div style="color:#007aff;font-size:12px;margin-top:4px;">● Unread</div>' : ''}
        `;
        msgElement.onclick = () => openMessage(msg.id);
        messagesList.appendChild(msgElement);
    });
}

function openMessage(msgId) {
    console.log('Opening message:', msgId);
    // Implement message view
}

function composeMessage() {
    console.log('Compose new message');
    // Implement compose UI
}

// ========================================
// Contacts App
// ========================================

function loadContacts() {
    const contactsList = document.getElementById('contacts-list');
    contactsList.innerHTML = '';

    if (contacts.length === 0) {
        contactsList.innerHTML = '<div style="text-align:center;padding:40px;color:#666;">No contacts</div>';
        return;
    }

    contacts.forEach(contact => {
        const contactElement = document.createElement('div');
        contactElement.className = 'contact-item';
        contactElement.innerHTML = `
            <div style="display:flex;align-items:center;gap:12px;">
                <div style="width:40px;height:40px;border-radius:50%;background:linear-gradient(135deg,#667eea,#764ba2);display:flex;align-items:center;justify-content:center;color:#fff;font-size:18px;font-weight:600;">
                    ${contact.name.charAt(0)}
                </div>
                <div style="flex:1;">
                    <div style="color:#fff;font-size:16px;margin-bottom:2px;">${contact.name}</div>
                    <div style="color:#999;font-size:13px;">${contact.number}</div>
                </div>
                ${contact.favorite ? '<i class="fas fa-star" style="color:#fbbf24;"></i>' : ''}
            </div>
        `;
        contactElement.onclick = () => callContact(contact.number);
        contactsList.appendChild(contactElement);
    });
}

function callContact(number) {
    phoneNumber = number;
    openApp('phone');
    document.getElementById('phone-number').value = phoneNumber;
}

function addContact() {
    console.log('Add new contact');
    // Implement add contact UI
}

// ========================================
// Notes App
// ========================================

function loadNotes() {
    const notesList = document.getElementById('notes-list');
    notesList.innerHTML = '';

    if (notes.length === 0) {
        notesList.innerHTML = '<div style="text-align:center;padding:40px;color:#666;">No notes</div>';
        return;
    }

    notes.forEach(note => {
        const noteElement = document.createElement('div');
        noteElement.className = 'note-item';
        noteElement.innerHTML = `
            <div style="color:#fff;font-size:16px;font-weight:600;margin-bottom:8px;">${note.title}</div>
            <div style="color:#999;font-size:13px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">${note.content}</div>
            <div style="color:#666;font-size:12px;margin-top:8px;">${formatTime(note.timestamp)}</div>
        `;
        noteElement.onclick = () => openNote(note.id);
        notesList.appendChild(noteElement);
    });
}

function openNote(noteId) {
    console.log('Opening note:', noteId);
    // Implement note editor
}

function newNote() {
    console.log('Create new note');
    // Implement new note UI
}

// ========================================
// Camera
// ========================================

function takePhoto() {
    if (isDemoMode) {
        console.log('📸 Demo: Photo taken');
        showNotification('Camera', 'Photo saved to gallery', 'success');
        return;
    }

    fetch(`https://${GetParentResourceName()}/takePhoto`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// ========================================
// Dynamic Island Notifications
// ========================================

function showDynamicIslandNotification(type, data) {
    const island = document.getElementById('dynamic-island');
    const content = document.getElementById('island-content');

    island.classList.add('expanded');

    if (type === 'call') {
        content.innerHTML = `
            <div style="text-align:center;">
                <i class="fas fa-phone" style="font-size:24px;margin-bottom:8px;"></i>
                <div style="font-size:16px;">${data.name}</div>
                <div style="font-size:12px;opacity:0.6;">Incoming Call</div>
            </div>
        `;
    } else if (type === 'message') {
        content.innerHTML = `
            <div style="text-align:center;">
                <i class="fas fa-comment" style="font-size:24px;margin-bottom:8px;"></i>
                <div style="font-size:16px;">${data.sender}</div>
                <div style="font-size:12px;opacity:0.6;">${data.message.substring(0, 30)}...</div>
            </div>
        `;
    }

    setTimeout(() => {
        island.classList.remove('expanded');
        content.innerHTML = '<i class="fas fa-circle"></i>';
    }, 3000);
}

// ========================================
// Notifications
// ========================================

function showNotification(title, message, type = 'info') {
    const popup = document.getElementById('notification-popup');
    
    popup.querySelector('.notification-app').textContent = title;
    popup.querySelector('.notification-title').textContent = title;
    popup.querySelector('.notification-message').textContent = message;
    
    popup.classList.add('show');
    
    setTimeout(() => {
        popup.classList.remove('show');
    }, 4000);
}

// ========================================
// Utility Functions
// ========================================

function formatTime(timestamp) {
    const date = new Date(timestamp);
    const now = new Date();
    const diff = now - date;

    if (diff < 60000) return 'Just now';
    if (diff < 3600000) return `${Math.floor(diff / 60000)}m ago`;
    if (diff < 86400000) return `${Math.floor(diff / 3600000)}h ago`;
    return date.toLocaleDateString();
}

function updateTime() {
    const now = new Date();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    const timeString = `${hours}:${minutes}`;

    document.querySelectorAll('.status-time, .lock-time').forEach(el => {
        if (el.classList.contains('lock-time')) {
            el.textContent = timeString;
        } else {
            el.textContent = timeString;
        }
    });

    const date = now.toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' });
    const lockDate = document.querySelector('.lock-date');
    if (lockDate) {
        lockDate.textContent = date;
    }
}

setInterval(updateTime, 1000);
updateTime();

function GetParentResourceName() {
    let resourceName = 'as-phone';
    if (window.location.href.includes('://nui-')) {
        const match = window.location.href.match(/nui-([^/]+)/);
        if (match) {
            resourceName = match[1];
        }
    }
    return resourceName;
}

// ========================================
// Event Listeners
// ========================================

document.addEventListener('DOMContentLoaded', () => {
    // PIN Setup Button
    const pinSetupBtn = document.getElementById('pin-setup-btn');
    if (pinSetupBtn) {
        pinSetupBtn.addEventListener('click', setupPIN);
    }

    // PIN Unlock Button
    const pinUnlockBtn = document.getElementById('pin-unlock-btn');
    if (pinUnlockBtn) {
        pinUnlockBtn.addEventListener('click', unlockDevice);
    }

    // Allow Enter key on PIN inputs
    const pinSetupInput = document.getElementById('pin-setup-confirm');
    if (pinSetupInput) {
        pinSetupInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') setupPIN();
        });
    }

    const pinUnlockInput = document.getElementById('pin-unlock-input');
    if (pinUnlockInput) {
        pinUnlockInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') unlockDevice();
        });
    }

    // App icons click
    document.querySelectorAll('.app-icon, .dock-icon').forEach(icon => {
        icon.addEventListener('click', () => {
            const appName = icon.getAttribute('data-app');
            openApp(appName);
        });
    });

    // Keypad
    document.querySelectorAll('.key').forEach(key => {
        key.addEventListener('click', () => {
            const keyValue = key.getAttribute('data-key');
            inputKey(keyValue);
        });
    });

    // Lock screen unlock
    const lockScreen = document.getElementById('lock-screen');
    if (lockScreen) {
        lockScreen.addEventListener('click', () => {
            lockScreen.classList.add('hidden');
        });
    }

    // ESC key to close
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            if (currentApp) {
                closeApp();
            } else if (isDemoMode) {
                console.log('ESC pressed - would close phone in FiveM');
            } else {
                fetch(`https://${GetParentResourceName()}/closePhone`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({})
                });
            }
        }
    });

    // Initialize demo mode
    if (isDemoMode) {
        console.log('🚀 Demo mode initialized');
        lockScreen.classList.add('hidden');
    }
});

// ========================================
// NUI Callbacks
// ========================================

RegisterNUICallback('closePhone', function(data, cb) {
    document.getElementById('phone-container').classList.add('hidden');
    cb('ok');
});

window.addEventListener('message', (event) => {
    const data = event.data;

    switch (data.action) {
        case 'open':
            document.getElementById('phone-container').classList.remove('hidden');
            if (data.data) {
                battery = data.data.battery || 100;
                isCharging = data.data.isCharging || false;
                messages = data.data.messages || [];
                contacts = data.data.contacts || [];
                notes = data.data.notes || [];
            }
            break;

        case 'close':
            document.getElementById('phone-container').classList.add('hidden');
            break;

        case 'incomingCall':
            showDynamicIslandNotification('call', data.data);
            break;

        case 'newMessage':
            messages.unshift(data.data);
            showDynamicIslandNotification('message', data.data);
            break;

        case 'updateBattery':
            battery = data.battery;
            isCharging = data.isCharging;
            document.querySelector('.battery-percent').textContent = `${battery}%`;
            break;

        case 'dynamicIslandNotification':
            showDynamicIslandNotification(data.type, data.data);
            break;
    }
});

function RegisterNUICallback(name, callback) {
    // NUI callback handler
}
