/**
 * Système de recherche dynamique dans les tableaux
 */

/**
 * Filtrer le tableau selon la recherche (version générique)
 */
function filterTable(searchInputId, tableSelector) {
    const searchInput = document.getElementById(searchInputId);
    if (!searchInput) return;
    
    const table = document.querySelector(tableSelector);
    if (!table) return;
    
    const filter = searchInput.value.toLowerCase().trim();
    const tbody = table.querySelector('tbody');
    if (!tbody) return;
    
    const rows = tbody.querySelectorAll('tr:not(.empty-state):not(.no-results)');
    let visibleCount = 0;
    
    rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        const isVisible = !filter || text.includes(filter);
        
        row.style.display = isVisible ? '' : 'none';
        
        if (isVisible) {
            visibleCount++;
        }
    });
    
    // Mettre à jour le compteur
    updateResultCount(visibleCount);
    
    // Gérer l'affichage "aucun résultat"
    handleNoResults(tbody, visibleCount, rows.length);
}

/**
 * Mise à jour du compteur de résultats
 */
function updateResultCount(count) {
    const counter = document.getElementById('resultCount');
    if (counter) {
        counter.textContent = count;
    }
}

/**
 * Gérer l'absence de résultats
 */
function handleNoResults(tbody, visibleCount, totalCount) {
    if (!tbody) return;
    
    // Supprimer l'ancien message "aucun résultat"
    const oldNoResults = tbody.querySelector('.no-results');
    if (oldNoResults) {
        oldNoResults.remove();
    }
    
    // Ajouter un message si aucun résultat
    if (visibleCount === 0 && totalCount > 0) {
        const noResultsRow = document.createElement('tr');
        noResultsRow.className = 'no-results';
        
        const colspan = tbody.closest('table').querySelector('tr').cells.length || 3;
        
        noResultsRow.innerHTML = `
            <td colspan="${colspan}" class="empty-state">
                <div class="empty-message">
                    <span aria-hidden="true" class="empty-icon">🔍</span>
                    <p>Aucun résultat trouvé pour cette recherche</p>
                </div>
            </td>
        `;
        tbody.appendChild(noResultsRow);
    }
}

/**
 * Effacer la recherche
 */
function clearSearch(searchInputId, tableSelector) {
    const searchInput = document.getElementById(searchInputId);
    if (searchInput) {
        searchInput.value = '';
        filterTable(searchInputId, tableSelector);
        searchInput.focus();
    }
}

/**
 * Effacer la recherche pour les occupations
 */
function clearSearchOccupation(inputId, tableSelector) {
    const input = document.getElementById(inputId);
    if (input) {
        input.value = '';
        filterTableOccupation(inputId, tableSelector);
        input.focus();
    }

    if (typeof updateStatusCounts === 'function') {
        updateStatusCounts();
    }
}