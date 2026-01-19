// AS Tablet - iPad Pro Script
const isDemoMode = !window.location.href.includes('://nui-');
let currentApp = null;
let notes = [];
let mail = [];
let files = [];
let isLoggedIn = false;
let userEmail = '';
let userPIN = '';
let emails = [];

// Mock data for demo
const mockNotes = [
    {id: 1, title: 'Meeting Notes', content: 'Discuss Q1 goals and deliverables...', timestamp: Date.now()},
    {id: 2, title: 'Project Ideas', content: 'New feature concepts...', timestamp: Date.now() - 3600000}
];

const mockMail = [
    {id: 1, from: 'System', subject: 'Welcome', content: 'Welcome to your tablet!', timestamp: Date.now()}
];

const mockEmails = [
    { id: 1, sender: 'welcome@mail.com', subject: 'Welcome to Mail!', preview: 'Thanks for signing up...', time: '10:30 AM', read: false },
    { id: 2, sender: 'notifications@system.com', subject: 'New Features Available', preview: 'Check out the latest updates...', time: 'Yesterday', read: true },
    { id: 3, sender: 'support@help.com', subject: 'Your Account Info', preview: 'Here is your account information...', time: '2 days ago', read: true }
];

if (isDemoMode) {
    notes = mockNotes;
    mail = mockMail;
    emails = mockEmails;
    console.log('📱 DEMO MODE - iPad Pro');
    
    // Check if PIN is set up
    setTimeout(() => {
        const storedPIN = localStorage.getItem('tablet_pin');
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
    localStorage.setItem('tablet_pin', pin);
    userPIN = pin;

    // Hide PIN setup and show home screen
    document.getElementById('pin-setup').classList.add('hidden');
    document.getElementById('pin-unlock').classList.remove('hidden');
}

function unlockDevice() {
    const input = document.getElementById('pin-unlock-input').value;
    const storedPIN = localStorage.getItem('tablet_pin');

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

function openTabletApp(appName) {
    const window = document.getElementById(`${appName}-window`);
    if (!window) return;
    currentApp = appName;
    window.classList.add('active');
    if (appName === 'notes') loadTabletNotes();
    if (appName === 'mail') loadTabletMail();
}

function closeTabletApp() {
    if (!currentApp) return;
    const window = document.getElementById(`${currentApp}-window`);
    if (window) window.classList.remove('active');
    currentApp = null;
}

function loadTabletNotes() {
    const list = document.getElementById('notes-list-tablet');
    list.innerHTML = '';
    notes.forEach(note => {
        const el = document.createElement('div');
        el.style.cssText = 'padding:15px;background:rgba(255,255,255,0.05);border-radius:12px;cursor:pointer;margin-bottom:10px;';
        el.innerHTML = `<div style="color:#fff;font-size:16px;font-weight:600;">${note.title}</div>
                        <div style="color:#999;font-size:13px;margin-top:4px;">${note.content.substring(0,50)}...</div>`;
        el.onclick = () => selectTabletNote(note);
        list.appendChild(el);
    });
}

function selectTabletNote(note) {
    document.getElementById('note-title-tablet').value = note.title;
    document.getElementById('note-content-tablet').value = note.content;
}

function saveTabletNote() {
    const title = document.getElementById('note-title-tablet').value;
    const content = document.getElementById('note-content-tablet').value;
    if (!title || !content) return;
    const note = {id: Date.now(), title, content, timestamp: Date.now()};
    notes.unshift(note);
    loadTabletNotes();
    console.log('Note saved:', note);
}

function loadTabletMail() {
    const list = document.getElementById('mail-list');
    list.innerHTML = '';
    mail.forEach(m => {
        const el = document.createElement('div');
        el.style.cssText = 'padding:15px;background:rgba(255,255,255,0.05);border-radius:12px;margin-bottom:10px;';
        el.innerHTML = `<div style="color:#fff;font-weight:600;">${m.from}</div>
                        <div style="color:#ccc;margin-top:4px;">${m.subject}</div>`;
        list.appendChild(el);
    });
}

// ========================================
// Casino Functions for Tablet
// ========================================

let casinoBalanceTablet = isDemoMode ? 5000 : 0;
let currentBetsTablet = [];
let deckTablet = [];
let dealerHandTablet = [];
let playerHandTablet = [];
let selectedPokerCardsTablet = [];

const slotSymbols = ['🍒', '🍋', '🍊', '🍇', '🍉', '⭐', '💎', '7️⃣'];
const redNumbers = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36];

function openCasinoGameTablet(game) {
    document.querySelector('.casino-games-tablet').style.display = 'none';
    document.querySelectorAll('.casino-game-screen-tablet').forEach(screen => {
        screen.classList.add('hidden');
    });
    document.getElementById(`${game}-game-tablet`).classList.remove('hidden');
    
    if (game === 'roulette') {
        initializeRouletteBoard Tablet();
    }
    
    updateCasinoBalanceTablet();
}

function backToLobbyTablet() {
    document.querySelector('.casino-games-tablet').style.display = 'grid';
    document.querySelectorAll('.casino-game-screen-tablet').forEach(screen => {
        screen.classList.add('hidden');
    });
    currentBetsTablet = [];
}

function updateCasinoBalanceTablet() {
    const balanceEl = document.getElementById('casino-balance-tablet');
    if (balanceEl) {
        balanceEl.textContent = `$${casinoBalanceTablet.toLocaleString()}`;
    }
}

// Slots Tablet
function spinSlotsTablet() {
    const betInput = document.getElementById('slots-bet-tablet');
    const bet = parseInt(betInput.value) || 50;
    
    if (bet < 10 || bet > 1000) return;
    if (bet > casinoBalanceTablet) return;
    
    const reel1 = document.getElementById('reel1-tablet');
    const reel2 = document.getElementById('reel2-tablet');
    const reel3 = document.getElementById('reel3-tablet');
    
    let spins = 0;
    const spinInterval = setInterval(() => {
        reel1.textContent = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
        reel2.textContent = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
        reel3.textContent = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
        spins++;
        
        if (spins >= 20) {
            clearInterval(spinInterval);
            
            const symbol1 = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
            const symbol2 = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
            const symbol3 = slotSymbols[Math.floor(Math.random() * slotSymbols.length)];
            
            reel1.textContent = symbol1;
            reel2.textContent = symbol2;
            reel3.textContent = symbol3;
            
            let winAmount = 0;
            let resultText = '';
            
            if (symbol1 === symbol2 && symbol2 === symbol3) {
                if (symbol1 === '💎') {
                    winAmount = bet * 100;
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
            
            const resultEl = document.getElementById('slots-result-tablet');
            if (winAmount > 0) {
                casinoBalanceTablet += winAmount;
                resultEl.innerHTML = `<div style="color: #4ade80; font-weight: bold;">${resultText}<br>You won $${winAmount.toLocaleString()}!</div>`;
            } else {
                casinoBalanceTablet -= bet;
                resultEl.innerHTML = `<div style="color: #ef4444;">${resultText}<br>You lost $${bet.toLocaleString()}</div>`;
            }
            
            updateCasinoBalanceTablet();
        }
    }, 100);
}

// Blackjack Tablet
function createDeckTablet() {
    const suits = ['♠', '♥', '♦', '♣'];
    const values = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K'];
    deckTablet = [];
    
    for (let i = 0; i < 6; i++) {
        for (let suit of suits) {
            for (let value of values) {
                deckTablet.push({ value, suit, display: `${value}${suit}` });
            }
        }
    }
    
    for (let i = deckTablet.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [deckTablet[i], deckTablet[j]] = [deckTablet[j], deckTablet[i]];
    }
}

function getCardValueTablet(card) {
    if (card.value === 'A') return 11;
    if (['J', 'Q', 'K'].includes(card.value)) return 10;
    return parseInt(card.value);
}

function calculateHandValueTablet(hand) {
    let value = 0;
    let aces = 0;
    
    for (let card of hand) {
        const cardValue = getCardValueTablet(card);
        value += cardValue;
        if (card.value === 'A') aces++;
    }
    
    while (value > 21 && aces > 0) {
        value -= 10;
        aces--;
    }
    
    return value;
}

function renderCardTablet(card, container) {
    const cardDiv = document.createElement('div');
    cardDiv.className = 'card';
    cardDiv.style.cssText = 'width:70px;height:100px;background:#fff;border:2px solid #333;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:22px;font-weight:bold;color:#000;box-shadow:0 4px 8px rgba(0,0,0,0.3);';
    if (card.suit === '♥' || card.suit === '♦') {
        cardDiv.style.color = '#dc2626';
    }
    cardDiv.textContent = card.display;
    container.appendChild(cardDiv);
}

function dealBlackjackTablet() {
    const betInput = document.getElementById('blackjack-bet-tablet');
    const bet = parseInt(betInput.value) || 100;
    
    if (bet < 50 || bet > 5000) return;
    if (bet > casinoBalanceTablet) return;
    
    createDeckTablet();
    dealerHandTablet = [deckTablet.pop(), deckTablet.pop()];
    playerHandTablet = [deckTablet.pop(), deckTablet.pop()];
    
    const dealerCards = document.getElementById('dealer-cards-tablet');
    const playerCards = document.getElementById('player-cards-tablet');
    dealerCards.innerHTML = '';
    playerCards.innerHTML = '';
    
    renderCardTablet(dealerHandTablet[0], dealerCards);
    const hiddenCard = document.createElement('div');
    hiddenCard.className = 'card';
    hiddenCard.style.cssText = 'width:70px;height:100px;background:#fff;border:2px solid #333;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:22px;';
    hiddenCard.textContent = '🂠';
    dealerCards.appendChild(hiddenCard);
    
    playerHandTablet.forEach(card => renderCardTablet(card, playerCards));
    
    document.getElementById('dealer-score-tablet').textContent = getCardValueTablet(dealerHandTablet[0]);
    document.getElementById('player-score-tablet').textContent = calculateHandValueTablet(playerHandTablet);
    
    document.getElementById('deal-btn-tablet').classList.add('hidden');
    document.getElementById('hit-btn-tablet').classList.remove('hidden');
    document.getElementById('stand-btn-tablet').classList.remove('hidden');
    document.getElementById('blackjack-result-tablet').textContent = '';
    
    if (calculateHandValueTablet(playerHandTablet) === 21) {
        standBlackjackTablet();
    }
}

function hitBlackjackTablet() {
    playerHandTablet.push(deckTablet.pop());
    
    const playerCards = document.getElementById('player-cards-tablet');
    playerCards.innerHTML = '';
    playerHandTablet.forEach(card => renderCardTablet(card, playerCards));
    
    const playerScore = calculateHandValueTablet(playerHandTablet);
    document.getElementById('player-score-tablet').textContent = playerScore;
    
    if (playerScore > 21) {
        endBlackjackTablet('bust');
    } else if (playerScore === 21) {
        standBlackjackTablet();
    }
}

function standBlackjackTablet() {
    document.getElementById('hit-btn-tablet').classList.add('hidden');
    document.getElementById('stand-btn-tablet').classList.add('hidden');
    
    const dealerCards = document.getElementById('dealer-cards-tablet');
    dealerCards.innerHTML = '';
    dealerHandTablet.forEach(card => renderCardTablet(card, dealerCards));
    
    while (calculateHandValueTablet(dealerHandTablet) < 17) {
        dealerHandTablet.push(deckTablet.pop());
        dealerCards.innerHTML = '';
        dealerHandTablet.forEach(card => renderCardTablet(card, dealerCards));
    }
    
    const dealerScore = calculateHandValueTablet(dealerHandTablet);
    const playerScore = calculateHandValueTablet(playerHandTablet);
    
    document.getElementById('dealer-score-tablet').textContent = dealerScore;
    
    if (dealerScore > 21) {
        endBlackjackTablet('dealer-bust');
    } else if (playerScore > dealerScore) {
        endBlackjackTablet('win');
    } else if (dealerScore > playerScore) {
        endBlackjackTablet('lose');
    } else {
        endBlackjackTablet('push');
    }
}

function endBlackjackTablet(result) {
    const betInput = document.getElementById('blackjack-bet-tablet');
    const bet = parseInt(betInput.value) || 100;
    const resultEl = document.getElementById('blackjack-result-tablet');
    
    let winAmount = 0;
    let resultText = '';
    
    switch(result) {
        case 'bust':
            resultText = '💥 BUST! You lose!';
            casinoBalanceTablet -= bet;
            break;
        case 'dealer-bust':
            resultText = '🎉 Dealer busts! You win!';
            winAmount = bet * 2;
            casinoBalanceTablet += winAmount - bet;
            break;
        case 'win':
            resultText = '🎉 You win!';
            winAmount = bet * 2;
            casinoBalanceTablet += winAmount - bet;
            break;
        case 'lose':
            resultText = '💸 Dealer wins!';
            casinoBalanceTablet -= bet;
            break;
        case 'push':
            resultText = '🤝 Push - Tie game!';
            break;
    }
    
    resultEl.innerHTML = `<div style="color: ${winAmount > 0 ? '#4ade80' : '#ef4444'}; font-weight: bold;">${resultText}</div>`;
    
    updateCasinoBalanceTablet();
    
    document.getElementById('deal-btn-tablet').classList.remove('hidden');
    document.getElementById('hit-btn-tablet').classList.add('hidden');
    document.getElementById('stand-btn-tablet').classList.add('hidden');
}

// Roulette Tablet
function initializeRouletteBoardTablet() {
    const numberGrid = document.getElementById('number-bets-tablet');
    if (!numberGrid || numberGrid.children.length > 0) return;
    
    for (let i = 0; i <= 36; i++) {
        const btn = document.createElement('button');
        btn.className = 'number-btn';
        btn.style.cssText = 'padding:12px;background:rgba(255,255,255,0.1);border:1px solid rgba(255,255,255,0.3);border-radius:6px;cursor:pointer;color:#fff;font-size:14px;transition:all 0.2s ease;';
        btn.textContent = i;
        btn.onclick = () => placeBetTablet(i);
        
        if (i === 0) {
            btn.style.gridColumn = 'span 12';
            btn.style.background = 'rgba(34, 197, 94, 0.2)';
        } else if (redNumbers.includes(i)) {
            btn.style.color = '#dc2626';
        } else {
            btn.style.color = '#000';
            btn.style.background = 'rgba(255, 255, 255, 0.8)';
        }
        
        numberGrid.appendChild(btn);
    }
}

function placeBetTablet(type) {
    const betInput = document.getElementById('roulette-bet-tablet');
    const bet = parseInt(betInput.value) || 50;
    
    if (bet < 25 || bet > 2500) return;
    
    currentBetsTablet.push({ type, amount: bet });
    updateCurrentBetsTablet();
}

function updateCurrentBetsTablet() {
    const betsEl = document.getElementById('current-bets-tablet');
    if (currentBetsTablet.length === 0) {
        betsEl.textContent = 'No bets placed';
        return;
    }
    
    const totalBet = currentBetsTablet.reduce((sum, bet) => sum + bet.amount, 0);
    betsEl.innerHTML = `<strong>Total Bet: $${totalBet}</strong><br>` +
        currentBetsTablet.map(bet => `${bet.type}: $${bet.amount}`).join('<br>');
}

function spinRouletteTablet() {
    if (currentBetsTablet.length === 0) return;
    
    const totalBet = currentBetsTablet.reduce((sum, bet) => sum + bet.amount, 0);
    
    if (totalBet > casinoBalanceTablet) return;
    
    const wheelNumber = document.getElementById('roulette-result-tablet');
    let spins = 0;
    const spinInterval = setInterval(() => {
        wheelNumber.textContent = Math.floor(Math.random() * 37);
        spins++;
        
        if (spins >= 30) {
            clearInterval(spinInterval);
            
            const result = Math.floor(Math.random() * 37);
            wheelNumber.textContent = result;
            
            let totalWin = 0;
            
            for (let bet of currentBetsTablet) {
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
            
            const resultEl = document.getElementById('roulette-result-text-tablet');
            const isRed = redNumbers.includes(result);
            const color = result === 0 ? 'green' : (isRed ? 'red' : 'black');
            
            if (totalWin > 0) {
                casinoBalanceTablet += totalWin - totalBet;
                resultEl.innerHTML = `<div style="color: #4ade80; font-weight: bold;">
                    🎡 ${result} (${color})<br>
                    You won $${totalWin.toLocaleString()}! (Profit: $${(totalWin - totalBet).toLocaleString()})
                </div>`;
            } else {
                casinoBalanceTablet -= totalBet;
                resultEl.innerHTML = `<div style="color: #ef4444; font-weight: bold;">
                    🎡 ${result} (${color})<br>
                    You lost $${totalBet.toLocaleString()}
                </div>`;
            }
            
            updateCasinoBalanceTablet();
            currentBetsTablet = [];
            updateCurrentBetsTablet();
        }
    }, 100);
}

// Poker Tablet
function dealPokerTablet() {
    const betInput = document.getElementById('poker-bet-tablet');
    const bet = parseInt(betInput.value) || 200;
    
    if (bet < 100 || bet > 10000) return;
    if (bet > casinoBalanceTablet) return;
    
    createDeckTablet();
    const hand = [];
    for (let i = 0; i < 5; i++) {
        hand.push(deckTablet.pop());
    }
    
    const handEl = document.getElementById('poker-hand-tablet');
    handEl.innerHTML = '';
    selectedPokerCardsTablet = [];
    
    hand.forEach((card, index) => {
        const cardDiv = document.createElement('div');
        cardDiv.className = 'poker-card';
        cardDiv.style.cssText = 'width:95px;height:133px;background:#fff;border:2px solid #333;border-radius:12px;display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:26px;font-weight:bold;color:#000;box-shadow:0 4px 8px rgba(0,0,0,0.3);cursor:pointer;transition:all 0.3s ease;';
        if (card.suit === '♥' || card.suit === '♦') {
            cardDiv.style.color = '#dc2626';
        }
        cardDiv.innerHTML = `<div>${card.value}</div><div style="font-size:38px;">${card.suit}</div>`;
        cardDiv.onclick = () => togglePokerCardTablet(index, cardDiv);
        cardDiv.dataset.index = index;
        handEl.appendChild(cardDiv);
    });
    
    window.currentPokerHandTablet = hand;
    document.getElementById('draw-btn-tablet').classList.remove('hidden');
    document.getElementById('poker-result-tablet').textContent = 'Select cards to hold, then click Draw';
}

function togglePokerCardTablet(index, cardDiv) {
    if (selectedPokerCardsTablet.includes(index)) {
        selectedPokerCardsTablet = selectedPokerCardsTablet.filter(i => i !== index);
        cardDiv.style.border = '2px solid #333';
        cardDiv.style.boxShadow = '0 4px 8px rgba(0,0,0,0.3)';
    } else {
        selectedPokerCardsTablet.push(index);
        cardDiv.style.border = '4px solid #ffd700';
        cardDiv.style.boxShadow = '0 8px 16px rgba(255, 215, 0, 0.5)';
    }
}

function drawPokerTablet() {
    const hand = window.currentPokerHandTablet;
    
    for (let i = 0; i < 5; i++) {
        if (!selectedPokerCardsTablet.includes(i)) {
            hand[i] = deckTablet.pop();
        }
    }
    
    const handEl = document.getElementById('poker-hand-tablet');
    handEl.innerHTML = '';
    
    hand.forEach(card => {
        const cardDiv = document.createElement('div');
        cardDiv.className = 'poker-card';
        cardDiv.style.cssText = 'width:95px;height:133px;background:#fff;border:2px solid #333;border-radius:12px;display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:26px;font-weight:bold;color:#000;box-shadow:0 4px 8px rgba(0,0,0,0.3);';
        if (card.suit === '♥' || card.suit === '♦') {
            cardDiv.style.color = '#dc2626';
        }
        cardDiv.innerHTML = `<div>${card.value}</div><div style="font-size:38px;">${card.suit}</div>`;
        handEl.appendChild(cardDiv);
    });
    
    const result = evaluatePokerHandTablet(hand);
    const betInput = document.getElementById('poker-bet-tablet');
    const bet = parseInt(betInput.value) || 200;
    
    let winAmount = 0;
    let resultText = result.hand;
    
    if (result.multiplier > 0) {
        winAmount = bet * result.multiplier;
        casinoBalanceTablet += winAmount;
        document.getElementById('poker-result-tablet').innerHTML = 
            `<div style="color: #4ade80; font-weight: bold;">🎉 ${resultText}!<br>You won $${winAmount.toLocaleString()}!</div>`;
    } else {
        casinoBalanceTablet -= bet;
        document.getElementById('poker-result-tablet').innerHTML = 
            `<div style="color: #ef4444; font-weight: bold;">No winning hand<br>You lost $${bet.toLocaleString()}</div>`;
    }
    
    updateCasinoBalanceTablet();
    document.getElementById('draw-btn-tablet').classList.add('hidden');
}

function evaluatePokerHandTablet(hand) {
    const values = hand.map(card => card.value);
    const suits = hand.map(card => card.suit);
    
    const valueCounts = {};
    const valueOrder = ['2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K', 'A'];
    
    values.forEach(v => valueCounts[v] = (valueCounts[v] || 0) + 1);
    
    const counts = Object.values(valueCounts).sort((a, b) => b - a);
    const isFlush = suits.every(s => s === suits[0]);
    
    const sortedValues = values.map(v => valueOrder.indexOf(v)).sort((a, b) => a - b);
    const isStraight = sortedValues.every((val, i) => i === 0 || val === sortedValues[i-1] + 1);
    const isRoyalStraight = JSON.stringify(sortedValues) === JSON.stringify([8, 9, 10, 11, 12]);
    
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

function updateTime() {
    const now = new Date();
    const time = now.toLocaleTimeString('en-US', {hour: '2-digit', minute: '2-digit'});
    const date = now.toLocaleDateString('en-US', {weekday: 'long', month: 'long', day: 'numeric'});
    document.querySelectorAll('.status-time, .widget-time').forEach(el => el.textContent = time);
    document.querySelectorAll('.status-date, .widget-date').forEach(el => el.textContent = date);
}

setInterval(updateTime, 1000);
updateTime();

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

    document.querySelectorAll('.app-icon-tablet, .dock-icon-tablet').forEach(icon => {
        icon.addEventListener('click', () => {
            const app = icon.getAttribute('data-app');
            openTabletApp(app);
        });
    });

    document.querySelector('.save-note-btn-tablet')?.addEventListener('click', saveTabletNote);
    document.querySelector('.new-note-btn-tablet')?.addEventListener('click', () => {
        document.getElementById('note-title-tablet').value = '';
        document.getElementById('note-content-tablet').value = '';
    });

    document.addEventListener('keydown', e => {
        if (e.key === 'Escape') {
            if (currentApp) closeTabletApp();
            else if (!isDemoMode) {
                fetch(`https://${GetParentResourceName()}/closeTablet`, {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({})
                });
            }
        }
    });

    if (isDemoMode) console.log('🚀 Demo initialized');
});

window.addEventListener('message', event => {
    const {action, data} = event.data;
    if (action === 'open') document.getElementById('tablet-container').classList.remove('hidden');
    if (action === 'close') document.getElementById('tablet-container').classList.add('hidden');
});

function GetParentResourceName() {
    return window.location.href.includes('://nui-') ? 
        (window.location.href.match(/nui-([^/]+)/) || ['', 'as-tablet'])[1] : 'as-tablet';
}

