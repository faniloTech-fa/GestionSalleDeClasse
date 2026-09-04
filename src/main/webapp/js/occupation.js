/**
 * Gestion des occupations
 * Fonctionnalités spécifiques aux occupations
 */

/**
 * Mise à jour du résumé de l'occupation
 */
function updateOccupationSummary() {
    const prof = document.getElementById('codeprof');
    const salle = document.getElementById('codesal');
    const date = document.getElementById('date');
    const heureDebut = document.getElementById('heureDebut');
    const heureFin = document.getElementById('heureFin');
    
    const summaryProf = document.querySelector('#summary-prof span');
    const summarySalle = document.querySelector('#summary-salle span');
    const summaryDate = document.querySelector('#summary-date span');
    const summaryHoraires = document.querySelector('#summary-horaires span');
    
    if (summaryProf && prof) {
        const selectedProf = prof.options[prof.selectedIndex];
        summaryProf.textContent = selectedProf.value ? selectedProf.text : '-';
    }
    
    if (summarySalle && salle) {
        const selectedSalle = salle.options[salle.selectedIndex];
        summarySalle.textContent = selectedSalle.value ? selectedSalle.text : '-';
    }
    
    if (summaryDate && date) {
        summaryDate.textContent = date.value || '-';
    }
    
    if (summaryHoraires && heureDebut && heureFin) {
        if (heureDebut.value && heureFin.value) {
            summaryHoraires.textContent = `${heureDebut.value} → ${heureFin.value}`;
        } else {
            summaryHoraires.textContent = '-';
        }
    }
}

/**
 * Gestion du toggle de libération dans le formulaire
 */
function handleLiberationToggle(checkbox) {
    if (checkbox && !checkbox.disabled && checkbox.checked) {
        const confirmed = confirm(
            '⚠️ Attention !\n\n' +
            'Vous allez libérer cette occupation.\n' +
            'Une fois libérée, elle ne pourra plus être modifiée.\n\n' +
            'Voulez-vous continuer ?'
        );
        
        if (!confirmed) {
            checkbox.checked = false;
            return false;
        }
    }
    
    return true;
}

/**
 * Confirmation de libération depuis la liste
 */
function confirmLiberation(button) {
    if (!button) return;

    // Prevent showing the confirmation twice in rapid succession
    if (button.dataset._confirming === 'true') return;
    button.dataset._confirming = 'true';

    const form = button.closest('form');
    const proceed = confirm(
        '🔓 Libérer cette occupation ?\n\n' +
        'Cette action est irréversible. Une fois libérée, l\'occupation ne pourra plus être modifiée.\n\n' +
        'Voulez-vous continuer ?'
    );

    if (proceed) {
        if (form) form.submit();
    } else {
        // reset flag so user can retry
        button.dataset._confirming = 'false';
    }
}

/**
 * Confirmation de suppression d'une occupation
 */
function confirmDeleteOccupation(profName, date) {
    return confirm(
        `🗑️ Supprimer l'occupation ?\n\n` +
        `Professeur : ${profName}\n` +
        `Date : ${date}\n\n` +
        `Cette action est irréversible. Voulez-vous continuer ?`
    );
}

/**
 * Filtrage par statut
 */
function filterByStatus(status) {
    const chips = document.querySelectorAll('.filter-chip');
    
    // Mise à jour des chips
    chips.forEach(chip => {
        chip.classList.remove('active');
        chip.setAttribute('aria-pressed', 'false');
    });
    
    const selectedChip = Array.from(chips).find(chip => chip.getAttribute('onclick').includes(`'${status}'`));
    if (selectedChip) {
        selectedChip.classList.add('active');
        selectedChip.setAttribute('aria-pressed', 'true');
    }

    window.occupationStatusFilter = status;
    filterTableOccupation('searchOcc', '#occTable');
}

/**
 * Mise à jour des compteurs de statut
 */
function updateStatusCounts() {
    const rows = document.querySelectorAll('#occTable tbody tr:not(.empty-state)');
    let countOccupe = 0;
    let countLibre = 0;
    
    rows.forEach(row => {
        if (row.style.display !== 'none') {
            const status = row.getAttribute('data-status');
            if (status === 'occupe') countOccupe++;
            if (status === 'libre') countLibre++;
        }
    });
    
    const countOccupeEl = document.getElementById('countOccupe');
    const countLibreEl = document.getElementById('countLibre');
    
    if (countOccupeEl) countOccupeEl.textContent = countOccupe;
    if (countLibreEl) countLibreEl.textContent = countLibre;
}

/**
 * Recherche spécifique aux occupations
 */
function filterTableOccupation(inputId, tableSelector) {
    const input = document.getElementById(inputId);
    if (!input) return;
    const filter = input.value.toLowerCase().trim();
    const table = document.querySelector(tableSelector);
    if (!table) return;
    const from = readDateInput('dateFrom');
    const to = readDateInput('dateTo');
    updateDateRangeStatus();
    const statusFilter = window.occupationStatusFilter || 'all';
    const rows = table.querySelectorAll('tbody tr:not(.empty-state):not(.no-results)');
    let visibleCount = 0;

    if (from !== null && to !== null && from > to) {
        document.getElementById('dateTo').setCustomValidity('La date de fin doit être après la date de début.');
    } else {
        document.getElementById('dateTo')?.setCustomValidity('');
    }

    rows.forEach(row => {
        const rowDateIso = normalizeDateValue(row.dataset.date || row.dataset.dateFr || '');
        const rowDate = dateToNumber(rowDateIso);
        const text = `${row.textContent} ${getDateAliases(rowDateIso)}`.toLowerCase();
        const matchesText = !filter || text.includes(filter);
        const matchesFrom = from === null || rowDate >= from;
        const matchesTo = to === null || rowDate <= to;
        const matchesStatus = statusFilter === 'all' || row.dataset.status === statusFilter;
        const validRange = from === null || to === null || from <= to;
        const isVisible = matchesText && matchesFrom && matchesTo && matchesStatus && validRange;
        row.style.display = isVisible ? '' : 'none';
        if (isVisible) visibleCount++;
    });

    updateResultCount(visibleCount);
    updateStatusCounts();
    handleNoResults(table.querySelector('tbody'), visibleCount, rows.length);
}

function normalizeDateValue(value) {
    const dateValue = String(value).trim();
    if (/^\d{4}-\d{2}-\d{2}$/.test(dateValue)) return dateValue;

    const frenchDate = dateValue.match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})$/);
    if (frenchDate) {
        return `${frenchDate[3]}-${frenchDate[2].padStart(2, '0')}-${frenchDate[1].padStart(2, '0')}`;
    }

    return '';
}

function dateToNumber(isoDate) {
    if (!isoDate) return null;
    const parts = isoDate.split('-').map(Number);
    if (parts.length !== 3 || parts.some(Number.isNaN)) return null;
    return parts[0] * 10000 + parts[1] * 100 + parts[2];
}

function readDateInput(inputId) {
    const input = document.getElementById(inputId);
    if (!input) return null;

    const value = input.value || input.getAttribute('value') || '';
    return dateToNumber(normalizeDateValue(value));
}

function getDateAliases(isoDate) {
    if (!isoDate) return '';
    const parts = isoDate.split('-');
    return `${isoDate} ${parts[2]}/${parts[1]}/${parts[0]}`;
}

function setDateRange(range) {
    const today = new Date();
    const from = new Date(today);
    const to = new Date(today);

    if (range === 'week') {
        const day = today.getDay() || 7;
        from.setDate(today.getDate() - day + 1);
        to.setDate(from.getDate() + 6);
    } else if (range === 'month') {
        from.setDate(1);
        to.setMonth(today.getMonth() + 1, 0);
    }

    document.getElementById('dateFrom').value = formatDateForInput(from);
    document.getElementById('dateTo').value = formatDateForInput(to);
    filterTableOccupation('searchOcc', '#occTable');
}

function clearDateRange() {
    document.getElementById('dateFrom').value = '';
    document.getElementById('dateTo').value = '';
    filterTableOccupation('searchOcc', '#occTable');
}

function updateDateRangeStatus() {
    const status = document.getElementById('date-range-status');
    if (!status) return;

    const from = document.getElementById('dateFrom')?.value || '';
    const to = document.getElementById('dateTo')?.value || '';
    if (!from && !to) {
        status.textContent = '';
    } else if (from && to) {
        status.textContent = `Période active : ${formatDateForDisplay(from)} au ${formatDateForDisplay(to)}`;
    } else {
        status.textContent = `À partir du ${formatDateForDisplay(from || to)}`;
    }
}

function formatDateForDisplay(value) {
    const isoDate = normalizeDateValue(value);
    if (!isoDate) return value;
    const parts = isoDate.split('-');
    return `${parts[2]}/${parts[1]}/${parts[0]}`;
}

function formatDateForInput(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}

function displayWeekdays() {
    const weekdays = ['Dimanche', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
    document.querySelectorAll('.date-weekday[data-date]').forEach(element => {
        const date = new Date(`${element.dataset.date}T00:00:00`);
        if (!Number.isNaN(date.getTime())) {
            element.textContent = weekdays[date.getDay()];
        }
    });
}

/**
 * Effacer la recherche
 */
function clearSearchOccupation(inputId, tableSelector) {
    const input = document.getElementById(inputId);
    if (input) {
        input.value = '';
        filterTableOccupation(inputId, tableSelector);
        input.focus();
    }
}

function refreshOccupationPage() {
    window.location.href = `${window.location.origin}${window.location.pathname}`;
}

// Initialisation au chargement
document.addEventListener('DOMContentLoaded', function() {
    displayWeekdays();
    updateDateRangeStatus();
    ['dateFrom', 'dateTo'].forEach(inputId => {
        const input = document.getElementById(inputId);
        if (input) {
            input.addEventListener('input', () => filterTableOccupation('searchOcc', '#occTable'));
            input.addEventListener('change', () => filterTableOccupation('searchOcc', '#occTable'));
        }
    });
    // Comptage initial des statuts
    updateStatusCounts();
});