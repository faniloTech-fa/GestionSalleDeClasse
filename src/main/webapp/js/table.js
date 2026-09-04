/**
 * Gestion du tableau de données
 * Fonctionnalités de tri et d'interaction
 * Version robuste avec vérification d'existence des éléments
 */

class TableManager {
    constructor(tableId) {
        this.table = document.getElementById(tableId);
        
        // Vérifier si la table existe avant d'initialiser
        if (!this.table) {
            return;
        }
        
        this.init();
    }
    
    init() {
        if (!this.table) return;
        
        this.addKeyboardNavigation();
        this.highlightRows();
    }
    
    /**
     * Navigation au clavier dans le tableau
     */
    addKeyboardNavigation() {
        if (!this.table) return;
        
        const tbody = this.table.querySelector('tbody');
        if (!tbody) return;
        
        const rows = tbody.querySelectorAll('tr:not(.empty-state):not(.no-results)');
        
        if (rows.length === 0) return;
        
        rows.forEach((row, index) => {
            row.setAttribute('tabindex', '0');
            row.setAttribute('role', 'row');
            
            row.addEventListener('keydown', (event) => {
                switch(event.key) {
                    case 'ArrowDown':
                        event.preventDefault();
                        this.focusRow(index + 1);
                        break;
                    case 'ArrowUp':
                        event.preventDefault();
                        this.focusRow(index - 1);
                        break;
                    case 'Enter':
                        event.preventDefault();
                        this.activateRow(row);
                        break;
                    case 'Home':
                        event.preventDefault();
                        this.focusRow(0);
                        break;
                    case 'End':
                        event.preventDefault();
                        this.focusRow(rows.length - 1);
                        break;
                }
            });
        });
    }
    
    /**
     * Focus sur une ligne spécifique
     */
    focusRow(index) {
        if (!this.table) return;
        
        const tbody = this.table.querySelector('tbody');
        if (!tbody) return;
        
        const rows = tbody.querySelectorAll('tr:not(.empty-state):not(.no-results)');
        
        if (index >= 0 && index < rows.length) {
            rows[index].focus();
        }
    }
    
    /**
     * Activer la première action d'une ligne
     */
    activateRow(row) {
        if (!row) return;
        
        const firstAction = row.querySelector('.btn-action, .btn-liberer, a');
        if (firstAction) {
            firstAction.click();
        }
    }
    
    /**
     * Surbrillance des lignes au survol
     */
    highlightRows() {
        if (!this.table) return;
        
        const tbody = this.table.querySelector('tbody');
        if (!tbody) return;
        
        const rows = tbody.querySelectorAll('tr:not(.empty-state):not(.no-results)');
        
        if (rows.length === 0) return;
        
        rows.forEach(row => {
            row.addEventListener('mouseenter', () => {
                row.style.backgroundColor = '#f8f9fa';
            });
            
            row.addEventListener('mouseleave', () => {
                row.style.backgroundColor = '';
            });
        });
    }
}

/**
 * Tri du tableau par colonne
 * Fonction générique qui s'adapte à toutes les tables
 */
function sortTable(columnIndex, tableId) {
    // Utiliser le paramètre tableId ou chercher automatiquement
    let table;
    
    if (tableId) {
        table = document.getElementById(tableId);
    } else {
        // Chercher la première table de données disponible
        table = document.querySelector('.data-table');
    }
    
    if (!table) {
        console.warn('Aucune table trouvée pour le tri');
        return;
    }
    
    const tbody = table.querySelector('tbody');
    if (!tbody) return;
    
    const rows = Array.from(tbody.querySelectorAll('tr:not(.empty-state):not(.no-results)'));
    
    if (rows.length === 0) return;
    
    // Déterminer la direction du tri
    const currentDir = table.getAttribute('data-sort-dir') || 'asc';
    const newDir = currentDir === 'asc' ? 'desc' : 'asc';
    table.setAttribute('data-sort-dir', newDir);
    
    // Trier les lignes
    rows.sort((a, b) => {
        const cellA = a.cells[columnIndex];
        const cellB = b.cells[columnIndex];
        
        if (!cellA || !cellB) return 0;
        
        const aValue = cellA.textContent.trim();
        const bValue = cellB.textContent.trim();
        
        if (newDir === 'asc') {
            return aValue.localeCompare(bValue, 'fr', { sensitivity: 'base' });
        } else {
            return bValue.localeCompare(aValue, 'fr', { sensitivity: 'base' });
        }
    });
    
    // Réinsérer les lignes triées
    rows.forEach(row => tbody.appendChild(row));
    
    // Mettre à jour les indicateurs visuels
    updateSortIndicators(columnIndex, newDir, table);
}

/**
 * Mise à jour des indicateurs de tri
 */
function updateSortIndicators(columnIndex, direction, table) {
    if (!table) return;
    
    const buttons = table.querySelectorAll('.sort-btn');
    
    buttons.forEach((btn, index) => {
        // Nettoyer les anciens indicateurs
        btn.textContent = btn.textContent.replace(' ↑', '').replace(' ↓', '');
        
        // Ajouter l'indicateur sur la colonne active
        if (index === columnIndex) {
            btn.textContent += direction === 'asc' ? ' ↑' : ' ↓';
        }
    });
}

/**
 * Confirmation de suppression générique
 */
function confirmDelete(name) {
    const message = `Êtes-vous sûr de vouloir supprimer "${name}" ?\n\nCette action est irréversible.`;
    return confirm(message);
}

/**
 * Confirmation de suppression pour les occupations
 */
function confirmDeleteOccupation(profName, date) {
    const message = `Êtes-vous sûr de vouloir supprimer cette occupation ?\n\nProfesseur : ${profName}\nDate : ${date}\n\nCette action est irréversible.`;
    return confirm(message);
}

/**
 * Initialisation intelligente au chargement
 * Détecte automatiquement la table présente sur la page
 */
document.addEventListener('DOMContentLoaded', function() {
    // Détecter quelle table est présente sur la page
    const tableIds = ['profTable', 'salleTable', 'occTable'];
    let tableFound = false;
    
    for (const tableId of tableIds) {
        const table = document.getElementById(tableId);
        if (table) {
            new TableManager(tableId);
            tableFound = true;
            break; // Une seule table par page
        }
    }
    
    // Si aucune table spécifique n'est trouvée, chercher une table générique
    if (!tableFound) {
        const genericTable = document.querySelector('.data-table');
        if (genericTable && genericTable.id) {
            new TableManager(genericTable.id);
        }
    }
});