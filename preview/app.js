// Consolidated Pricing Configuration
const config = {
    rates: {
        solid: 3.50,
        flake: 5.00,
        metallic: 8.00
    },
    multipliers: {
        clean: 1.0,
        stained: 1.15,
        coated: 1.30,
        cracked: 1.50
    },
    minPrice: 750.00,
    discounts: [
        { threshold: 2500, percent: 0.15 },
        { threshold: 1000, percent: 0.10 },
        { threshold: 500, percent: 0.05 }
    ]
};

let jobs = [
    {
        id: 1,
        name: "North Loop Garage",
        address: "712 N Loop Blvd, Austin",
        status: "estimate",
        price: 2250.00,
        sqft: 450
    },
    {
        id: 2,
        name: "Warehouse Beta",
        address: "1500 Industrial Pkwy",
        status: "active",
        price: 15400.00,
        sqft: 3200
    },
    {
        id: 3,
        name: "Smith Residence",
        address: "442 Oak Ln",
        status: "complete",
        price: 850.00,
        sqft: 200
    }
];

let currentFilter = "all";

// Elements
const jobList = document.getElementById('job-list');
const addJobBtn = document.getElementById('add-job-btn');
const estimateSheet = document.getElementById('estimate-sheet');
const cancelBtn = document.getElementById('cancel-btn');
const saveBtn = document.getElementById('save-btn');
const estimateForm = document.getElementById('estimate-form');
const chipButtons = document.querySelectorAll('.chip');
const coveBaseToggle = document.getElementById('cove-base-toggle');
const coveBaseInput = document.getElementById('cove-base');

// Pricing Elements
const sqftInput = document.getElementById('sqft');
const conditionInput = document.getElementById('surface-condition');
const typeInput = document.getElementById('coating-type');
const baseRateVal = document.getElementById('base-rate-display');
const prepMultVal = document.getElementById('prep-multiplier-display');
const discountSection = document.getElementById('summary-discounts');
const minPriceNotice = document.getElementById('min-price-notice');
const totalVal = document.getElementById('total-price');

// Initialize
function init() {
    renderJobs();
    setupEventListeners();
}

function renderJobs() {
    const filteredJobs = currentFilter === 'all'
        ? jobs
        : jobs.filter(job => job.status === currentFilter);

    jobList.innerHTML = filteredJobs.map(job => `
        <div class="job-card">
            <div class="job-header">
                <span class="job-name">${job.name}</span>
                <span class="status-pill" style="background: ${getStatusColor(job.status)}22; color: ${getStatusColor(job.status)}">
                    ${job.status}
                </span>
            </div>
            <div class="job-address">
                <svg width="14" height="14" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"/></svg>
                ${job.address}
            </div>
            <div class="job-meta">
                <span class="job-sqft">${job.sqft} sqft</span>
                <span class="job-price">$${job.price.toLocaleString(undefined, { minimumFractionDigits: 2 })}</span>
            </div>
        </div>
    `).join('');
}

function getStatusColor(status) {
    switch (status) {
        case 'estimate': return '#3B82F6';
        case 'active': return '#F59E0B';
        case 'complete': return '#10B981';
        default: return '#A1A1AA';
    }
}

function calculateEstimate() {
    const sqft = parseFloat(sqftInput.value) || 0;
    const condition = conditionInput.value;
    const type = typeInput.value;

    // 1. Base Rate
    const baseRate = config.rates[type] || 0;
    let total = sqft * baseRate;
    baseRateVal.textContent = `$${(sqft * baseRate).toFixed(2)}`;

    // 2. Prep Multiplier
    const multiplier = config.multipliers[condition] || 1.0;
    total *= multiplier;
    prepMultVal.textContent = `x ${multiplier}`;

    // 3. Cove Base (Fixed $150 simulation for now)
    if (coveBaseInput.checked) {
        total += 150;
    }

    // 4. Discounts
    discountSection.innerHTML = '';
    let activeDiscount = 0;
    for (const d of config.discounts) {
        if (sqft >= d.threshold) {
            activeDiscount = d.percent;
            discountSection.innerHTML = `
                <div class="summary-row">
                    <span>Large Area Discount</span>
                    <span class="discount-tag">-${(d.percent * 100)}%</span>
                </div>
            `;
            break;
        }
    }
    total *= (1 - activeDiscount);

    // 5. Minimum Price
    const isMinPrice = total < config.minPrice && sqft > 0;
    const finalTotal = isMinPrice ? config.minPrice : total;

    minPriceNotice.style.display = isMinPrice ? 'block' : 'none';
    totalVal.textContent = `$${finalTotal.toLocaleString(undefined, { minimumFractionDigits: 2 })}`;

    validateForm();
}

function validateForm() {
    const name = document.getElementById('job-name').value;
    const address = document.getElementById('address').value;
    const sqft = parseFloat(sqftInput.value);
    saveBtn.disabled = !(name && address && sqft > 0);
}

function setupEventListeners() {
    addJobBtn.addEventListener('click', () => {
        estimateSheet.classList.add('active');
        // Simulate AI Scan
        setTimeout(() => {
            document.querySelector('.scan-text').textContent = "Analysis Complete";
            document.querySelector('.scan-line').style.display = 'none';
        }, 3000);
    });

    cancelBtn.addEventListener('click', () => {
        estimateSheet.classList.remove('active');
        estimateForm.reset();
        coveBaseInput.checked = false;
        coveBaseToggle.classList.remove('active');
        calculateEstimate();
    });

    coveBaseToggle.addEventListener('click', () => {
        coveBaseInput.checked = !coveBaseInput.checked;
        coveBaseToggle.classList.toggle('active');
        calculateEstimate();
    });

    [sqftInput, conditionInput, typeInput].forEach(el => {
        el.addEventListener('input', calculateEstimate);
    });

    document.getElementById('job-name').addEventListener('input', validateForm);
    document.getElementById('address').addEventListener('input', validateForm);

    chipButtons.forEach(button => {
        button.addEventListener('click', () => {
            chipButtons.forEach(b => b.classList.remove('active'));
            button.classList.add('active');
            currentFilter = button.dataset.filter;
            renderJobs();
        });
    });

    saveBtn.addEventListener('click', (e) => {
        e.preventDefault();
        const price = parseFloat(totalVal.textContent.replace('$', '').replace(/,/g, ''));
        jobs.unshift({
            id: Date.now(),
            name: document.getElementById('job-name').value,
            address: document.getElementById('address').value,
            status: "estimate",
            price: price,
            sqft: parseFloat(sqftInput.value)
        });
        renderJobs();
        cancelBtn.click();
    });
}

init();
