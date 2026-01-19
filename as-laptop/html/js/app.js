// ========================================
// AS Laptop - Main Application Script
// ========================================

let currentApp = null;
let currentNote = null;
let notes = [];
let emails = [];
let blackmarketItems = [];
let playerMoney = 0;
let isLoggedIn = false;
let userEmail = '';
let userPIN = '';

// Calculator state
let calcDisplay = '0';
let calcFirstOperand = null;
let calcOperator = null;
let calcWaitingForSecondOperand = false;

// Demo mode detection (running in browser vs FiveM)
const isDemoMode = !window.location.href.includes('://nui-');

// Mock data for demo mode
const mockBlackmarketItems = [
    { id: 1, name: 'Lockpick', price: 150, category: 'tools', image: 'lockpick.png', description: 'Used to pick locked doors and vehicles' },
    { id: 2, name: 'Advanced Lockpick', price: 500, category: 'tools', image: 'advancedlockpick.png', description: 'High-quality lockpick for advanced locks' },
    { id: 3, name: 'Weapon Parts', price: 2500, category: 'weapons', image: 'weaponparts.png', description: 'Illegal weapon components' },
    { id: 4, name: 'USB Drive', price: 300, category: 'electronics', image: 'usb.png', description: 'Encrypted storage device' },
    { id: 5, name: 'Fake ID', price: 1000, category: 'documents', image: 'fakeid.png', description: 'Forged identification documents' },
    { id: 6, name: 'Radio Jammer', price: 3500, category: 'electronics', image: 'jammer.png', description: 'Blocks radio frequencies' },
    { id: 7, name: 'Hacking Device', price: 5000, category: 'electronics', image: 'hackdevice.png', description: 'Advanced hacking tool' },
    { id: 8, name: 'Thermal Drill', price: 7500, category: 'tools', image: 'drill.png', description: 'Heavy-duty drilling equipment' }
];

const mockEmails = [
    { id: 1, sender: 'System', subject: 'Welcome to Darknet', message: 'Welcome to the secure email system. Your communications are encrypted.', timestamp: Date.now() - 3600000, read: false },
    { id: 2, sender: 'John Doe', subject: 'Meeting Tonight', message: 'Hey, lets meet at the usual spot at 9 PM. Got some business to discuss.', timestamp: Date.now() - 7200000, read: true },
    { id: 3, sender: 'Anonymous', subject: 'Job Opportunity', message: 'I have a lucrative job for you. Check your laptop for details.', timestamp: Date.now() - 86400000, read: false }
];

const mockNotes = [
    { id: 1, title: 'Important Contacts', content: 'Dealer: 555-0123\nMechanic: 555-0456\nFence: 555-0789', lastModified: Date.now() - 3600000 },
    { id: 2, title: 'Safe Combinations', content: 'Warehouse: 1234\nApartment: 5678\nOffice: 9012', lastModified: Date.now() - 7200000 },
    { id: 3, title: 'Shopping List', content: '- Lockpicks\n- USB Drives\n- Hacking Device', lastModified: Date.now() - 86400000 }
];

if (isDemoMode) {
    playerMoney = 15000;
    blackmarketItems = mockBlackmarketItems;
    emails = mockEmails;
    notes = mockNotes;
    console.log('🖥️ DEMO MODE ACTIVE - Running in browser with mock data');
    console.log('💰 Player Money:', playerMoney);
    
    // Check if PIN is set up
    setTimeout(() => {
        const storedPIN = localStorage.getItem('laptop_pin');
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

    // Save PIN to localStorage
    localStorage.setItem('laptop_pin', pin);
    userPIN = pin;

    // Hide PIN setup and show home screen
    document.getElementById('pin-setup').classList.add('hidden');
    document.getElementById('pin-unlock').classList.remove('hidden');

    console.log('PIN created successfully');
}

function unlockDevice() {
    const input = document.getElementById('pin-unlock-input').value;
    const storedPIN = localStorage.getItem('laptop_pin');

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

    console.log('Device unlocked');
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
    loadLaptopEmails();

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
    loadLaptopEmails();

    console.log('Account created:', email);
}

function loadLaptopEmails() {
    const emailList = document.getElementById('inbox-list');
    if (!emailList) return;

    emailList.innerHTML = '';
    
    emails.forEach(email => {
        const emailDiv = document.createElement('div');
        emailDiv.className = 'inbox-item';
        emailDiv.innerHTML = `
            <div class="inbox-item-sender">${email.sender}</div>
            <div class="inbox-item-subject">${email.subject}</div>
            <div class="inbox-item-preview">${email.message ? email.message.substring(0, 50) + '...' : ''}</div>
        `;
        emailList.appendChild(emailDiv);
    });
}

function composeEmail() {
    alert('Compose email feature - Coming soon!');
}

// ========================================
// Window Management
// ========================================

function openApp(appName) {
    // Close current app if any
    if (currentApp) {
        const currentWindow = document.getElementById(`${currentApp}-app`);
        if (currentWindow) {
            currentWindow.classList.remove('active');
        }
    }
    
    // Open new app
    const appWindow = document.getElementById(`${appName}-app`);
    if (appWindow) {
        appWindow.classList.remove('minimized');
        appWindow.classList.add('active');
        currentApp = appName;
        
        // Load app-specific data
        if (appName === 'blackmarket') {
            loadBlackmarket();
        } else if (appName === 'email') {
            loadEmails();
        } else if (appName === 'notes') {
            loadNotes();
        }
    }
}

function closeApp(appName) {
    const appWindow = document.getElementById(`${appName}-app`);
    if (appWindow) {
        appWindow.classList.remove('active');
        if (currentApp === appName) {
            currentApp = null;
        }
    }
}

function minimizeApp(appName) {
    const appWindow = document.getElementById(`${appName}-app`);
    if (appWindow) {
        appWindow.classList.add('minimized');
        setTimeout(() => {
            appWindow.classList.remove('active');
        }, 300);
        if (currentApp === appName) {
            currentApp = null;
        }
    }
}

// ========================================
// Browser Functions
// ========================================

function navigateToURL(url) {
    const urlInput = document.getElementById('url-input');
    urlInput.value = url;
    
    if (isDemoMode) {
        console.log('🌐 Demo: Navigate to URL:', url);
        showNotification('Browser', `Demo: Would navigate to ${url}`, 'info');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/browser:navigate`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ url: url })
    });
    
    showNotification('Browser', `Navigating to ${url}`, 'info');
}

function searchWeb(query) {
    if (isDemoMode) {
        console.log('🔍 Demo: Search for:', query);
        showNotification('Browser', `Demo: Would search for "${query}"`, 'info');
        const urlInput = document.getElementById('url-input');
        if (urlInput) {
            urlInput.value = `https://www.google.com/search?q=${encodeURIComponent(query)}`;
        }
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/browser:search`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ query: query })
    });
    
    showNotification('Browser', `Searching for: ${query}`, 'info');
}

// ========================================
// Blackmarket Functions
// ========================================

function loadBlackmarket() {
    if (isDemoMode) {
        console.log('🛒 Demo: Loading blackmarket items');
        renderBlackmarketItems(mockBlackmarketItems);
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/blackmarket:getItems`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });
}

function renderBlackmarketItems(items) {
    blackmarketItems = items;
    const container = document.getElementById('market-items');
    container.innerHTML = '';
    
    items.forEach(item => {
        const itemElement = document.createElement('div');
        itemElement.className = 'market-item';
        itemElement.setAttribute('data-category', item.category || 'all');
        itemElement.innerHTML = `
            <div class="item-icon">
                <i class="${item.icon || 'fas fa-box'}"></i>
            </div>
            <div class="item-name">${item.name}</div>
            <div class="item-description">${item.description || 'No description available'}</div>
            <div class="item-footer">
                <div class="item-price">$${item.price.toLocaleString()}</div>
                <button class="buy-btn" onclick="purchaseItem('${item.item}', ${item.price})">Buy</button>
            </div>
        `;
        container.appendChild(itemElement);
    });
}

function filterBlackmarket(category) {
    const items = document.querySelectorAll('.market-item');
    items.forEach(item => {
        if (category === 'all' || item.getAttribute('data-category') === category) {
            item.style.display = 'block';
        } else {
            item.style.display = 'none';
        }
    });
}

function purchaseItem(itemName, price) {
    if (playerMoney < price) {
        showNotification('Purchase Failed', 'Insufficient funds', 'error');
        return;
    }
    
    if (isDemoMode) {
        console.log('💰 Demo: Purchase item:', itemName, 'for $' + price);
        playerMoney -= price;
        updateMoneyDisplay();
        showNotification('Purchase Complete', `Bought ${itemName} for $${price}`, 'success');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/blackmarket:purchase`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ item: itemName, price: price })
    });
}

// ========================================
// Email Functions
// ========================================

function loadEmails() {
    if (isDemoMode) {
        console.log('📧 Demo: Loading emails');
        renderEmails(mockEmails);
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/email:getInbox`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });
}

function renderEmails(emailList) {
    emails = emailList;
    const container = document.getElementById('email-items');
    container.innerHTML = '';
    
    if (emailList.length === 0) {
        container.innerHTML = '<div style="padding: 32px; text-align: center; color: #999;">No emails</div>';
        return;
    }
    
    emailList.forEach((email, index) => {
        const emailElement = document.createElement('div');
        emailElement.className = `email-item ${email.read ? '' : 'unread'}`;
        emailElement.onclick = () => viewEmail(index);
        emailElement.innerHTML = `
            <div class="email-sender">${email.sender}</div>
            <div class="email-subject">${email.subject}</div>
            <div class="email-preview">${email.message.substring(0, 50)}...</div>
        `;
        container.appendChild(emailElement);
    });
}

function viewEmail(index) {
    const email = emails[index];
    const emailView = document.querySelector('.email-view');
    
    emailView.innerHTML = `
        <div style="padding: 32px;">
            <div style="border-bottom: 2px solid #e0e0e0; padding-bottom: 16px; margin-bottom: 24px;">
                <h2 style="font-size: 24px; margin-bottom: 8px;">${email.subject}</h2>
                <div style="color: #666; font-size: 14px;">
                    <span style="font-weight: 600;">From:</span> ${email.sender}
                </div>
                <div style="color: #999; font-size: 12px; margin-top: 4px;">${email.date || new Date().toLocaleString()}</div>
            </div>
            <div style="font-size: 15px; line-height: 1.8; color: #333;">
                ${email.message}
            </div>
        </div>
    `;
}

function composeEmail() {
    const emailView = document.querySelector('.email-view');
    
    emailView.innerHTML = `
        <div style="padding: 32px;">
            <h2 style="font-size: 24px; margin-bottom: 24px;">New Email</h2>
            <div style="margin-bottom: 16px;">
                <input type="text" id="email-to" placeholder="To:" style="width: 100%; padding: 12px; border: 2px solid #e0e0e0; border-radius: 8px; outline: none;">
            </div>
            <div style="margin-bottom: 16px;">
                <input type="text" id="email-subject" placeholder="Subject:" style="width: 100%; padding: 12px; border: 2px solid #e0e0e0; border-radius: 8px; outline: none;">
            </div>
            <div style="margin-bottom: 24px;">
                <textarea id="email-message" placeholder="Message:" style="width: 100%; height: 200px; padding: 12px; border: 2px solid #e0e0e0; border-radius: 8px; outline: none; resize: vertical;"></textarea>
            </div>
            <button onclick="sendEmail()" style="padding: 12px 32px; border: none; background: linear-gradient(145deg, #667eea, #764ba2); color: white; border-radius: 8px; cursor: pointer; font-weight: 600;">
                <i class="fas fa-paper-plane"></i> Send
            </button>
        </div>
    `;
}

function sendEmail() {
    const to = document.getElementById('email-to').value;
    const subject = document.getElementById('email-subject').value;
    const message = document.getElementById('email-message').value;
    
    if (!to || !subject || !message) {
        showNotification('Error', 'Please fill all fields', 'error');
        return;
    }
    
    if (isDemoMode) {
        console.log('📤 Demo: Send email to', to, 'Subject:', subject);
        showNotification('Email Sent', 'Your email has been sent successfully', 'success');
        const newEmail = {
            id: mockEmails.length + 1,
            sender: 'Me',
            subject: subject,
            message: message,
            timestamp: Date.now(),
            read: true
        };
        mockEmails.unshift(newEmail);
        loadEmails();
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/email:send`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ to, subject, message })
    });
}

// ========================================
// Notes Functions
// ========================================

function loadNotes() {
    if (isDemoMode) {
        console.log('📝 Demo: Loading notes');
        renderNotes(mockNotes);
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/notes:get`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });
}

function renderNotes(notesList) {
    notes = notesList;
    const container = document.getElementById('notes-list');
    container.innerHTML = '';
    
    if (notesList.length === 0) {
        container.innerHTML = '<div style="padding: 16px; text-align: center; color: #999; font-size: 12px;">No notes yet</div>';
        return;
    }
    
    notesList.forEach((note, index) => {
        const noteElement = document.createElement('div');
        noteElement.className = `note-item ${currentNote === index ? 'active' : ''}`;
        noteElement.onclick = () => selectNote(index);
        noteElement.innerHTML = `
            <div class="note-item-title">${note.title || 'Untitled'}</div>
            <div class="note-item-preview">${note.content.substring(0, 40)}...</div>
        `;
        container.appendChild(noteElement);
    });
}

function selectNote(index) {
    currentNote = index;
    const note = notes[index];
    
    document.getElementById('note-title').value = note.title;
    document.getElementById('note-content').value = note.content;
    
    // Update active state
    document.querySelectorAll('.note-item').forEach((item, i) => {
        if (i === index) {
            item.classList.add('active');
        } else {
            item.classList.remove('active');
        }
    });
}

function newNote() {
    currentNote = null;
    document.getElementById('note-title').value = '';
    document.getElementById('note-content').value = '';
    
    document.querySelectorAll('.note-item').forEach(item => {
        item.classList.remove('active');
    });
}

function saveNote() {
    const title = document.getElementById('note-title').value;
    const content = document.getElementById('note-content').value;
    
    if (!title || !content) {
        showNotification('Error', 'Please add a title and content', 'error');
        return;
    }
    
    if (isDemoMode) {
        console.log('💾 Demo: Save note:', title);
        const newNote = {
            id: mockNotes.length + 1,
            title: title,
            content: content,
            lastModified: Date.now()
        };
        
        if (currentNote !== null) {
            mockNotes[currentNote] = newNote;
        } else {
            mockNotes.unshift(newNote);
        }
        
        showNotification('Note Saved', 'Your note has been saved successfully', 'success');
        loadNotes();
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/notes:save`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ title, content })
    });
}

// ========================================
// Calculator Functions
// ========================================

function updateCalcDisplay() {
    document.getElementById('calc-display').textContent = calcDisplay;
}

function inputCalcDigit(digit) {
    if (calcWaitingForSecondOperand) {
        calcDisplay = String(digit);
        calcWaitingForSecondOperand = false;
    } else {
        calcDisplay = calcDisplay === '0' ? String(digit) : calcDisplay + digit;
    }
    updateCalcDisplay();
}

function inputCalcDecimal() {
    if (calcWaitingForSecondOperand) {
        calcDisplay = '0.';
        calcWaitingForSecondOperand = false;
        return;
    }
    
    if (!calcDisplay.includes('.')) {
        calcDisplay += '.';
    }
    updateCalcDisplay();
}

function handleCalcOperator(nextOperator) {
    const inputValue = parseFloat(calcDisplay);
    
    if (calcFirstOperand === null && !isNaN(inputValue)) {
        calcFirstOperand = inputValue;
    } else if (calcOperator) {
        const result = calculate(calcFirstOperand, inputValue, calcOperator);
        calcDisplay = `${parseFloat(result.toFixed(7))}`;
        calcFirstOperand = result;
    }
    
    calcWaitingForSecondOperand = true;
    calcOperator = nextOperator;
    updateCalcDisplay();
}

function calculate(firstOperand, secondOperand, operator) {
    switch (operator) {
        case '+':
            return firstOperand + secondOperand;
        case '-':
            return firstOperand - secondOperand;
        case '×':
            return firstOperand * secondOperand;
        case '÷':
            return firstOperand / secondOperand;
        case '%':
            return firstOperand % secondOperand;
        default:
            return secondOperand;
    }
}

function resetCalc() {
    calcDisplay = '0';
    calcFirstOperand = null;
    calcOperator = null;
    calcWaitingForSecondOperand = false;
    updateCalcDisplay();
}

// ========================================
// Notification System
// ========================================

function showNotification(title, message, type = 'info') {
    const container = document.getElementById('notifications');
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.innerHTML = `
        <div class="notification-title">${title}</div>
        <div class="notification-message">${message}</div>
    `;
    
    container.appendChild(notification);
    
    setTimeout(() => {
        notification.style.animation = 'slideIn 0.3s ease reverse';
        setTimeout(() => {
            notification.remove();
        }, 300);
    }, 3000);
}

// ========================================
// Helper Functions
// ========================================

function updateMoneyDisplay() {
    const cashDisplay = document.getElementById('player-cash');
    if (cashDisplay) {
        cashDisplay.textContent = `$${playerMoney.toLocaleString()}`;
    }
}

// ========================================
// Clock Update
// ========================================

function updateClock() {
    const now = new Date();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    const timeDisplay = document.querySelector('.time-display');
    if (timeDisplay) {
        timeDisplay.textContent = `${hours}:${minutes}`;
    }
}

setInterval(updateClock, 1000);
updateClock();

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

    // Dock items
    document.querySelectorAll('.dock-item').forEach(item => {
        item.addEventListener('click', () => {
            const appName = item.getAttribute('data-app');
            openApp(appName);
        });
    });
    
    // Window controls
    document.querySelectorAll('.control-btn').forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const action = btn.getAttribute('data-action');
            const appWindow = btn.closest('.app-window');
            const appName = appWindow.id.replace('-app', '');
            
            if (action === 'close') {
                closeApp(appName);
            } else if (action === 'minimize') {
                minimizeApp(appName);
            }
        });
    });
    
    // Menu bar close button
    document.querySelector('.menu-bar .close-btn')?.addEventListener('click', () => {
        if (isDemoMode) {
            console.log('❌ Demo: Close laptop (would hide UI in FiveM)');
            showNotification('Laptop', 'Demo mode - laptop would close in FiveM', 'info');
            return;
        }
        
        fetch(`https://${GetParentResourceName()}/closeLaptop`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({})
        });
    });
    
    // Browser search
    document.getElementById('search-btn')?.addEventListener('click', () => {
        const query = document.getElementById('search-input').value;
        if (query) {
            searchWeb(query);
        }
    });
    
    document.getElementById('search-input')?.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') {
            const query = e.target.value;
            if (query) {
                searchWeb(query);
            }
        }
    });
    
    // Quick links
    document.querySelectorAll('.quick-link').forEach(link => {
        link.addEventListener('click', () => {
            const url = link.getAttribute('data-url');
            navigateToURL(url);
        });
    });
    
    // URL input
    document.getElementById('url-input')?.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') {
            navigateToURL(e.target.value);
        }
    });
    
    // Blackmarket filters
    document.querySelectorAll('.filter-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            const category = btn.getAttribute('data-category');
            filterBlackmarket(category);
        });
    });
    
    // Email compose button
    document.querySelector('.compose-btn')?.addEventListener('click', composeEmail);
    
    // Email refresh button
    document.querySelector('.refresh-btn')?.addEventListener('click', loadEmails);
    
    // Notes new button
    document.querySelector('.new-note-btn')?.addEventListener('click', newNote);
    
    // Notes save button
    document.querySelector('.save-note-btn')?.addEventListener('click', saveNote);
    
    // Calculator buttons
    document.querySelectorAll('.calc-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            const btnText = btn.textContent;
            
            if (btn.classList.contains('clear')) {
                resetCalc();
            } else if (btn.classList.contains('equals')) {
                handleCalcOperator('=');
                calcOperator = null;
            } else if (btn.classList.contains('operator')) {
                handleCalcOperator(btnText);
            } else if (btnText === '.') {
                inputCalcDecimal();
            } else if (btnText === '±') {
                calcDisplay = String(parseFloat(calcDisplay) * -1);
                updateCalcDisplay();
            } else {
                inputCalcDigit(btnText);
            }
        });
    });
    
    // ESC key to close laptop
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            if (isDemoMode) {
                console.log('❌ Demo: ESC pressed - would close laptop in FiveM');
                return;
            }
            
            fetch(`https://${GetParentResourceName()}/closeLaptop`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            });
        }
    });
    
    // Initialize demo mode if active
    if (isDemoMode) {
        console.log('🚀 Initializing demo mode...');
        updateMoneyDisplay();
    }
});

// ========================================
// NUI Callbacks from Lua
// ========================================

window.addEventListener('message', (event) => {
    const data = event.data;
    
    switch (data.action) {
        case 'open':
            document.getElementById('laptop-container').classList.remove('hidden');
            break;
            
        case 'close':
            document.getElementById('laptop-container').classList.add('hidden');
            break;
            
        case 'updateMoney':
            playerMoney = data.money;
            const cashDisplay = document.getElementById('player-cash');
            if (cashDisplay) {
                cashDisplay.textContent = `$${data.money.toLocaleString()}`;
            }
            break;
            
        case 'loadBlackmarketItems':
            renderBlackmarketItems(data.items);
            break;
            
        case 'loadEmails':
            renderEmails(data.emails);
            break;
            
        case 'loadNotes':
            renderNotes(data.notes);
            break;
            
        case 'notification':
            showNotification(data.title, data.message, data.type);
            break;
            
        case 'purchaseSuccess':
            showNotification('Purchase Complete', data.message, 'success');
            playerMoney = data.newBalance;
            document.getElementById('player-cash').textContent = `$${data.newBalance.toLocaleString()}`;
            break;
            
        case 'purchaseFailed':
            showNotification('Purchase Failed', data.message, 'error');
            break;
            
        case 'emailSent':
            showNotification('Email Sent', 'Your email has been sent successfully', 'success');
            loadEmails();
            break;
            
        case 'noteSaved':
            showNotification('Note Saved', 'Your note has been saved successfully', 'success');
            loadNotes();
            break;

        case 'updateCasinoBalance':
            casinoBalance = data.balance;
            const balanceEl = document.getElementById('casino-balance');
            if (balanceEl) {
                balanceEl.textContent = `$${data.balance.toLocaleString()}`;
            }
            break;

        case 'casinoBetResult':
            handleCasinoBetResult(data);
            break;
    }
});

// ========================================
// Casino Functions
// ========================================

let casinoBalance = isDemoMode ? 5000 : 0;
let currentBets = [];
let currentGame = null;
let deck = [];
let dealerHand = [];
let playerHand = [];
let selectedPokerCards = [];

const slotSymbols = ['🍒', '🍋', '🍊', '🍇', '🍉', '⭐', '💎', '7️⃣'];
const redNumbers = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36];

function openCasinoGame(game) {
    document.querySelector('.casino-games').style.display = 'none';
    document.querySelectorAll('.casino-game-screen').forEach(screen => {
        screen.classList.add('hidden');
    });
    document.getElementById(`${game}-game`).classList.remove('hidden');
    currentGame = game;

    if (game === 'roulette') {
        initializeRouletteBoard();
    }

    updateCasinoBalance();
}

function backToLobby() {
    document.querySelector('.casino-games').style.display = 'grid';
    document.querySelectorAll('.casino-game-screen').forEach(screen => {
        screen.classList.add('hidden');
    });
    currentGame = null;
    currentBets = [];
}

function updateCasinoBalance() {
    const balanceEl = document.getElementById('casino-balance');
    if (balanceEl) {
        balanceEl.textContent = `$${casinoBalance.toLocaleString()}`;
    }
}

// Slots Game
function spinSlots() {
    const betInput = document.getElementById('slots-bet');
    const bet = parseInt(betInput.value) || 50;
    
    if (bet < 10 || bet > 1000) {
        showNotification('Invalid Bet', 'Bet must be between $10 and $1,000', 'error');
        return;
    }

    if (bet > casinoBalance) {
        showNotification('Insufficient Funds', 'You do not have enough money', 'error');
        return;
    }

    // Animate reels
    const reel1 = document.getElementById('reel1');
    const reel2 = document.getElementById('reel2');
    const reel3 = document.getElementById('reel3');
    
    let spins = 0;
    const spinInterval = setInterval(() => {
        reel1.textContent = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
        reel2.textContent = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
        reel3.textContent = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
        spins++;
        
        if (spins >= 20) {
            clearInterval(spinInterval);
            
            // Final result
            const symbol1 = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
            const symbol2 = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
            const symbol3 = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
            
            reel1.textContent = symbol1;
            reel2.textContent = symbol2;
            reel3.textContent = symbol3;
            
            // Check win
            let winAmount = 0;
            let resultText = '';
            
            if (symbol1 === symbol2 && symbol2 === symbol3) {
                if (symbol1 === '💎') {
                    winAmount = bet * 100; // Jackpot!
                    resultText = '💎 JACKPOT! 💎';
                } else if (symbol1 === '7️⃣') {
                    winAmount = bet * 50;
                    resultText = '🎰 LUCKY SEVENS! 🎰';
                } else if (symbol1 === '⭐') {
                    winAmount = bet * 25;
                    resultText = '⭐ TRIPLE STARS! ⭐';
                } else {
                    winAmount = bet * 10;
                    resultText = `🎉 Triple ${symbol1}! 🎉`;
                }
            } else if (symbol1 === symbol2 || symbol2 === symbol3 || symbol1 === symbol3) {
                winAmount = bet * 2;
                resultText = '✨ Double Match! ✨';
            } else {
                resultText = '💸 No match - Try again!';
            }
            
            const resultEl = document.getElementById('slots-result');
            if (winAmount > 0) {
                casinoBalance += winAmount;
                resultEl.innerHTML = `<div style="color: #4ade80; font-weight: bold;">${resultText}<br>You won $${winAmount.toLocaleString()}!</div>`;
            } else {
                casinoBalance -= bet;
                resultEl.innerHTML = `<div style="color: #ef4444;">${resultText}<br>You lost $${bet.toLocaleString()}</div>`;
            }
            
            updateCasinoBalance();
            
            if (!isDemoMode) {
                fetch(`https://${GetParentResourceName()}/casinoBet`, {
                    method: 'POST',
                    body: JSON.stringify({
                        game: 'slots',
                        bet: bet,
                        win: winAmount > bet,
                        amount: winAmount - bet
                    })
                });
            }
        }
    }, 100);
}

// Blackjack Game
function createDeck() {
    const suits = ['♠', '♥', '♦', '♣'];
    const values = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K'];
    deck = [];
    
    for (let i = 0; i < 6; i++) { // 6 decks
        for (let suit of suits) {
            for (let value of values) {
                deck.push({ value, suit, display: `${value}${suit}` });
            }
        }
    }
    
    // Shuffle
    for (let i = deck.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [deck[i], deck[j]] = [deck[j], deck[i]];
    }
}

function getCardValue(card) {
    if (card.value === 'A') return 11;
    if (['J', 'Q', 'K'].includes(card.value)) return 10;
    return parseInt(card.value);
}

function calculateHandValue(hand) {
    let value = 0;
    let aces = 0;
    
    for (let card of hand) {
        const cardValue = getCardValue(card);
        value += cardValue;
        if (card.value === 'A') aces++;
    }
    
    while (value > 21 && aces > 0) {
        value -= 10;
        aces--;
    }
    
    return value;
}

function renderCard(card, container) {
    const cardDiv = document.createElement('div');
    cardDiv.className = 'card';
    if (card.suit === '♥' || card.suit === '♦') {
        cardDiv.classList.add('red');
    }
    cardDiv.textContent = card.display;
    container.appendChild(cardDiv);
}

function dealBlackjack() {
    const betInput = document.getElementById('blackjack-bet');
    const bet = parseInt(betInput.value) || 100;
    
    if (bet < 50 || bet > 5000) {
        showNotification('Invalid Bet', 'Bet must be between $50 and $5,000', 'error');
        return;
    }

    if (bet > casinoBalance) {
        showNotification('Insufficient Funds', 'You do not have enough money', 'error');
        return;
    }

    createDeck();
    dealerHand = [deck.pop(), deck.pop()];
    playerHand = [deck.pop(), deck.pop()];
    
    const dealerCards = document.getElementById('dealer-cards');
    const playerCards = document.getElementById('player-cards');
    dealerCards.innerHTML = '';
    playerCards.innerHTML = '';
    
    // Show only one dealer card
    renderCard(dealerHand[0], dealerCards);
    const hiddenCard = document.createElement('div');
    hiddenCard.className = 'card';
    hiddenCard.textContent = '🂠';
    dealerCards.appendChild(hiddenCard);
    
    // Show both player cards
    playerHand.forEach(card => renderCard(card, playerCards));
    
    document.getElementById('dealer-score').textContent = getCardValue(dealerHand[0]);
    document.getElementById('player-score').textContent = calculateHandValue(playerHand);
    
    document.getElementById('deal-btn').classList.add('hidden');
    document.getElementById('hit-btn').classList.remove('hidden');
    document.getElementById('stand-btn').classList.remove('hidden');
    document.getElementById('blackjack-result').textContent = '';
    
    // Check for blackjack
    if (calculateHandValue(playerHand) === 21) {
        standBlackjack();
    }
}

function hitBlackjack() {
    playerHand.push(deck.pop());
    
    const playerCards = document.getElementById('player-cards');
    playerCards.innerHTML = '';
    playerHand.forEach(card => renderCard(card, playerCards));
    
    const playerScore = calculateHandValue(playerHand);
    document.getElementById('player-score').textContent = playerScore;
    
    if (playerScore > 21) {
        endBlackjack('bust');
    } else if (playerScore === 21) {
        standBlackjack();
    }
}

function standBlackjack() {
    document.getElementById('hit-btn').classList.add('hidden');
    document.getElementById('stand-btn').classList.add('hidden');
    
    // Reveal dealer's hidden card
    const dealerCards = document.getElementById('dealer-cards');
    dealerCards.innerHTML = '';
    dealerHand.forEach(card => renderCard(card, dealerCards));
    
    // Dealer hits until 17 or higher
    while (calculateHandValue(dealerHand) < 17) {
        dealerHand.push(deck.pop());
        dealerCards.innerHTML = '';
        dealerHand.forEach(card => renderCard(card, dealerCards));
    }
    
    const dealerScore = calculateHandValue(dealerHand);
    const playerScore = calculateHandValue(playerHand);
    
    document.getElementById('dealer-score').textContent = dealerScore;
    
    if (dealerScore > 21) {
        endBlackjack('dealer-bust');
    } else if (playerScore > dealerScore) {
        endBlackjack('win');
    } else if (dealerScore > playerScore) {
        endBlackjack('lose');
    } else {
        endBlackjack('push');
    }
}

function endBlackjack(result) {
    const betInput = document.getElementById('blackjack-bet');
    const bet = parseInt(betInput.value) || 100;
    const resultEl = document.getElementById('blackjack-result');
    
    let winAmount = 0;
    let resultText = '';
    
    switch(result) {
        case 'bust':
            resultText = '💥 BUST! You lose!';
            casinoBalance -= bet;
            break;
        case 'dealer-bust':
            resultText = '🎉 Dealer busts! You win!';
            winAmount = bet * 2;
            casinoBalance += winAmount - bet;
            break;
        case 'win':
            resultText = '🎉 You win!';
            winAmount = bet * 2;
            casinoBalance += winAmount - bet;
            break;
        case 'lose':
            resultText = '💸 Dealer wins!';
            casinoBalance -= bet;
            break;
        case 'push':
            resultText = '🤝 Push - Tie game!';
            break;
    }
    
    resultEl.innerHTML = `<div style="color: ${winAmount > 0 ? '#4ade80' : '#ef4444'}; font-weight: bold;">${resultText}</div>`;
    
    updateCasinoBalance();
    
    document.getElementById('deal-btn').classList.remove('hidden');
    document.getElementById('hit-btn').classList.add('hidden');
    document.getElementById('stand-btn').classList.add('hidden');
    
    if (!isDemoMode) {
        fetch(`https://${GetParentResourceName()}/casinoBet`, {
            method: 'POST',
            body: JSON.stringify({
                game: 'blackjack',
                bet: bet,
                win: winAmount > 0,
                amount: winAmount - bet
            })
        });
    }
}

// Roulette Game
function initializeRouletteBoard() {
    const numberGrid = document.getElementById('number-bets');
    if (!numberGrid || numberGrid.children.length > 0) return;
    
    for (let i = 0; i <= 36; i++) {
        const btn = document.createElement('button');
        btn.className = 'number-btn';
        btn.textContent = i;
        btn.onclick = () => placeBet(i);
        
        if (i === 0) {
            btn.style.gridColumn = 'span 12';
            btn.style.background = 'rgba(34, 197, 94, 0.2)';
        } else if (redNumbers.includes(i)) {
            btn.classList.add('red');
        } else {
            btn.classList.add('black');
        }
        
        numberGrid.appendChild(btn);
    }
}

function placeBet(type) {
    const betInput = document.getElementById('roulette-bet');
    const bet = parseInt(betInput.value) || 50;
    
    if (bet < 25 || bet > 2500) {
        showNotification('Invalid Bet', 'Bet must be between $25 and $2,500', 'error');
        return;
    }

    currentBets.push({ type, amount: bet });
    updateCurrentBets();
}

function updateCurrentBets() {
    const betsEl = document.getElementById('current-bets');
    if (currentBets.length === 0) {
        betsEl.textContent = 'No bets placed';
        return;
    }
    
    const totalBet = currentBets.reduce((sum, bet) => sum + bet.amount, 0);
    betsEl.innerHTML = `<strong>Total Bet: $${totalBet}</strong><br>` +
        currentBets.map(bet => `${bet.type}: $${bet.amount}`).join('<br>');
}

function spinRoulette() {
    if (currentBets.length === 0) {
        showNotification('No Bets', 'Please place at least one bet', 'error');
        return;
    }
    
    const totalBet = currentBets.reduce((sum, bet) => sum + bet.amount, 0);
    
    if (totalBet > casinoBalance) {
        showNotification('Insufficient Funds', 'You do not have enough money', 'error');
        return;
    }
    
    // Spin animation
    const wheelNumber = document.getElementById('roulette-result');
    let spins = 0;
    const spinInterval = setInterval(() => {
        wheelNumber.textContent = Math.floor(Math.random() * 37);
        spins++;
        
        if (spins >= 30) {
            clearInterval(spinInterval);
            
            const result = Math.floor(Math.random() * 37);
            wheelNumber.textContent = result;
            
            let totalWin = 0;
            
            for (let bet of currentBets) {
                let won = false;
                let payout = 0;
                
                if (typeof bet.type === 'number' && bet.type === result) {
                    won = true;
                    payout = bet.amount * 35;
                } else if (bet.type === 'red' && redNumbers.includes(result)) {
                    won = true;
                    payout = bet.amount;
                } else if (bet.type === 'black' && !redNumbers.includes(result) && result !== 0) {
                    won = true;
                    payout = bet.amount;
                } else if (bet.type === 'even' && result % 2 === 0 && result !== 0) {
                    won = true;
                    payout = bet.amount;
                } else if (bet.type === 'odd' && result % 2 === 1) {
                    won = true;
                    payout = bet.amount;
                } else if (bet.type === 'low' && result >= 1 && result <= 18) {
                    won = true;
                    payout = bet.amount;
                } else if (bet.type === 'high' && result >= 19 && result <= 36) {
                    won = true;
                    payout = bet.amount;
                }
                
                if (won) {
                    totalWin += payout + bet.amount;
                }
            }
            
            const resultEl = document.getElementById('roulette-result-text');
            const isRed = redNumbers.includes(result);
            const color = result === 0 ? 'green' : (isRed ? 'red' : 'black');
            
            if (totalWin > 0) {
                casinoBalance += totalWin - totalBet;
                resultEl.innerHTML = `<div style="color: #4ade80; font-weight: bold;">
                    🎡 ${result} (${color})<br>
                    You won $${totalWin.toLocaleString()}! (Profit: $${(totalWin - totalBet).toLocaleString()})
                </div>`;
            } else {
                casinoBalance -= totalBet;
                resultEl.innerHTML = `<div style="color: #ef4444; font-weight: bold;">
                    🎡 ${result} (${color})<br>
                    You lost $${totalBet.toLocaleString()}
                </div>`;
            }
            
            updateCasinoBalance();
            currentBets = [];
            updateCurrentBets();
            
            if (!isDemoMode) {
                fetch(`https://${GetParentResourceName()}/casinoBet`, {
                    method: 'POST',
                    body: JSON.stringify({
                        game: 'roulette',
                        bet: totalBet,
                        win: totalWin > totalBet,
                        amount: totalWin - totalBet
                    })
                });
            }
        }
    }, 100);
}

// Poker Game
function dealPoker() {
    const betInput = document.getElementById('poker-bet');
    const bet = parseInt(betInput.value) || 200;
    
    if (bet < 100 || bet > 10000) {
        showNotification('Invalid Bet', 'Bet must be between $100 and $10,000', 'error');
        return;
    }

    if (bet > casinoBalance) {
        showNotification('Insufficient Funds', 'You do not have enough money', 'error');
        return;
    }

    createDeck();
    const hand = [];
    for (let i = 0; i < 5; i++) {
        hand.push(deck.pop());
    }
    
    const handEl = document.getElementById('poker-hand');
    handEl.innerHTML = '';
    selectedPokerCards = [];
    
    hand.forEach((card, index) => {
        const cardDiv = document.createElement('div');
        cardDiv.className = 'poker-card';
        if (card.suit === '♥' || card.suit === '♦') {
            cardDiv.classList.add('hearts');
        }
        cardDiv.innerHTML = `<div>${card.value}</div><div class="suit">${card.suit}</div>`;
        cardDiv.onclick = () => togglePokerCard(index, cardDiv);
        cardDiv.dataset.index = index;
        handEl.appendChild(cardDiv);
    });
    
    window.currentPokerHand = hand;
    document.getElementById('draw-btn').classList.remove('hidden');
    document.getElementById('poker-result').textContent = 'Select cards to hold, then click Draw';
}

function togglePokerCard(index, cardDiv) {
    if (selectedPokerCards.includes(index)) {
        selectedPokerCards = selectedPokerCards.filter(i => i !== index);
        cardDiv.classList.remove('selected');
    } else {
        selectedPokerCards.push(index);
        cardDiv.classList.add('selected');
    }
}

function drawPoker() {
    const hand = window.currentPokerHand;
    
    for (let i = 0; i < 5; i++) {
        if (!selectedPokerCards.includes(i)) {
            hand[i] = deck.pop();
        }
    }
    
    const handEl = document.getElementById('poker-hand');
    handEl.innerHTML = '';
    
    hand.forEach(card => {
        const cardDiv = document.createElement('div');
        cardDiv.className = 'poker-card';
        if (card.suit === '♥' || card.suit === '♦') {
            cardDiv.classList.add('hearts');
        }
        cardDiv.innerHTML = `<div>${card.value}</div><div class="suit">${card.suit}</div>`;
        handEl.appendChild(cardDiv);
    });
    
    const result = evaluatePokerHand(hand);
    const betInput = document.getElementById('poker-bet');
    const bet = parseInt(betInput.value) || 200;
    
    let winAmount = 0;
    let resultText = result.hand;
    
    if (result.multiplier > 0) {
        winAmount = bet * result.multiplier;
        casinoBalance += winAmount;
        document.getElementById('poker-result').innerHTML = 
            `<div style="color: #4ade80; font-weight: bold;">🎉 ${resultText}!<br>You won $${winAmount.toLocaleString()}!</div>`;
    } else {
        casinoBalance -= bet;
        document.getElementById('poker-result').innerHTML = 
            `<div style="color: #ef4444; font-weight: bold;">No winning hand<br>You lost $${bet.toLocaleString()}</div>`;
    }
    
    updateCasinoBalance();
    document.getElementById('draw-btn').classList.add('hidden');
    
    if (!isDemoMode) {
        fetch(`https://${GetParentResourceName()}/casinoBet`, {
            method: 'POST',
            body: JSON.stringify({
                game: 'poker',
                bet: bet,
                win: winAmount > 0,
                amount: winAmount - bet
            })
        });
    }
}

function evaluatePokerHand(hand) {
    const values = hand.map(card => card.value);
    const suits = hand.map(card => card.suit);
    
    const valueCounts = {};
    const valueOrder = ['2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K', 'A'];
    
    values.forEach(v => valueCounts[v] = (valueCounts[v] || 0) + 1);
    
    const counts = Object.values(valueCounts).sort((a, b) => b - a);
    const isFlush = suits.every(s => s === suits[0]);
    
    const sortedValues = values.map(v => valueOrder.indexOf(v)).sort((a, b) => a - b);
    const isStraight = sortedValues.every((val, i) => i === 0 || val === sortedValues[i-1] + 1);
    const isRoyalStraight = JSON.stringify(sortedValues) === JSON.stringify([8, 9, 10, 11, 12]); // 10, J, Q, K, A
    
    if (isFlush && isRoyalStraight) return { hand: 'Royal Flush', multiplier: 250 };
    if (isFlush && isStraight) return { hand: 'Straight Flush', multiplier: 50 };
    if (counts[0] === 4) return { hand: 'Four of a Kind', multiplier: 25 };
    if (counts[0] === 3 && counts[1] === 2) return { hand: 'Full House', multiplier: 9 };
    if (isFlush) return { hand: 'Flush', multiplier: 6 };
    if (isStraight) return { hand: 'Straight', multiplier: 4 };
    if (counts[0] === 3) return { hand: 'Three of a Kind', multiplier: 3 };
    if (counts[0] === 2 && counts[1] === 2) return { hand: 'Two Pair', multiplier: 2 };
    if (counts[0] === 2) {
        const pairValue = Object.keys(valueCounts).find(k => valueCounts[k] === 2);
        if (['J', 'Q', 'K', 'A'].includes(pairValue)) {
            return { hand: 'Pair (Jacks or Better)', multiplier: 1 };
        }
    }
    
    return { hand: 'High Card', multiplier: 0 };
}

function handleCasinoBetResult(data) {
    casinoBalance = data.newBalance;
    updateCasinoBalance();
}

// Helper function to get resource name
function GetParentResourceName() {
    let resourceName = 'as-laptop';
    if (window.location.href.includes('://nui-')) {
        const match = window.location.href.match(/nui-([^/]+)/);
        if (match) {
            resourceName = match[1];
        }
    }
    return resourceName;
}

