let currentInsurances = [];

window.addEventListener('message', (event) => {
    const data = event.data;
    
    if (data.action === 'openInsurance') {
        currentInsurances = data.insurances || [];
        openUI();
        renderInsurances();
    } else if (data.action === 'updateInsurances') {
        currentInsurances = data.insurances || [];
        renderInsurances();
    }
});

function openUI() {
    document.getElementById('insurance-container').classList.remove('hidden');
}

function closeInsurance() {
    document.getElementById('insurance-container').classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/closeUI`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

function switchTab(tabName) {
    // Hide all tabs
    document.querySelectorAll('.tab-section').forEach(tab => {
        tab.classList.remove('active');
    });
    
    // Remove active from all buttons
    document.querySelectorAll('.tab-btn').forEach(btn => {
        btn.classList.remove('active');
    });
    
    // Show selected tab
    document.getElementById(tabName).classList.add('active');
    
    // Activate button
    event.target.classList.add('active');
}

function renderInsurances() {
    const list = document.getElementById('insurances-list');
    list.innerHTML = '';
    
    if (currentInsurances.length === 0) {
        list.innerHTML = '<div class="no-insurance"><i class="fas fa-shield-alt"></i><br><br>No active insurances found<br><small>Purchase insurance to protect your vehicle</small></div>';
        return;
    }
    
    currentInsurances.forEach(insurance => {
        const expiryDate = new Date(insurance.expiry_date * 1000);
        const daysLeft = Math.ceil((expiryDate - Date.now()) / (1000 * 60 * 60 * 24));
        
        const item = document.createElement('div');
        item.className = 'insurance-item';
        item.innerHTML = `
            <div class="insurance-info">
                <div class="insurance-plate">${insurance.plate}</div>
                <div class="insurance-plan">${formatPlan(insurance.plan)} Plan</div>
                <div class="insurance-expiry">
                    <i class="fas fa-calendar"></i> Expires in ${daysLeft} days | 
                    <i class="fas fa-file-contract"></i> Claims: ${insurance.claims_made}
                </div>
            </div>
            <div class="insurance-actions">
                <button class="claim-btn" onclick="fileClaim(${insurance.id})">
                    <i class="fas fa-hand-holding-usd"></i> File Claim
                </button>
                <button class="cancel-btn" onclick="cancelInsurance(${insurance.id})">
                    <i class="fas fa-times"></i> Cancel
                </button>
            </div>
        `;
        list.appendChild(item);
    });
}

function formatPlan(plan) {
    return plan.charAt(0).toUpperCase() + plan.slice(1);
}

function purchaseInsurance(plan) {
    fetch(`https://${GetParentResourceName()}/purchaseInsurance`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ plan: plan })
    }).then(resp => resp.json()).then(resp => {
        if (resp && !resp.success) {
            // Error handled on server
        }
    });
}

function fileClaim(insuranceId) {
    fetch(`https://${GetParentResourceName()}/fileClaim`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ insuranceId: insuranceId })
    });
}

function cancelInsurance(insuranceId) {
    if (confirm('Are you sure you want to cancel this insurance? You will not receive a refund.')) {
        fetch(`https://${GetParentResourceName()}/cancelInsurance`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ insuranceId: insuranceId })
        });
    }
}

function GetParentResourceName() {
    return window.location.href.includes('://nui-') ? 
        (window.location.href.match(/nui-([^/]+)/) || ['', 'as-insurance'])[1] : 'as-insurance';
}

// ESC to close
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        closeInsurance();
    }
});
