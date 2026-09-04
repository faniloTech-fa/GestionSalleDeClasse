/**
 * Application de Gestion des Salles
 * JavaScript principal - Interactions utilisateur
 */

document.addEventListener('DOMContentLoaded', function() {
    'use strict';

    // Initialisation des fonctionnalités
    initNavigation();
    initAccessibility();
    initCardInteractions();
    initFormValidation();
});

/**
 * Gestion de la navigation
 */
function initNavigation() {
    const navLinks = document.querySelectorAll('.nav-link');
    
    if (navLinks.length === 0) return;
    
    navLinks.forEach(link => {
        // Navigation au clavier améliorée
        link.addEventListener('keydown', function(event) {
            if (event.key === 'Enter' || event.key === ' ') {
                event.preventDefault();
                this.click();
            }
        });
    });
}

/**
 * Gestion de l'accessibilité
 */
function initAccessibility() {
    const accessibilityBtn = document.querySelector('.accessibility-btn');
    
    if (accessibilityBtn) {
        accessibilityBtn.addEventListener('click', toggleAccessibility);
    }
    
    // Détection des préférences système
    checkSystemPreferences();
}

/**
 * Bascule des options d'accessibilité
 */
function toggleAccessibility() {
    const body = document.body;
    
    const choice = confirm(
        'Options d\'accessibilité :\n\n' +
        'OK = Activer/Désactiver le contraste élevé\n' +
        'Annuler = Annuler'
    );
    
    if (choice) {
        body.classList.toggle('high-contrast');
        
        const message = body.classList.contains('high-contrast') ? 
            'Mode contraste élevé activé' : 
            'Mode contraste élevé désactivé';
        announceForScreenReader(message);
    }
}

/**
 * Annonce pour les lecteurs d'écran
 */
function announceForScreenReader(message) {
    const announcement = document.createElement('div');
    announcement.setAttribute('aria-live', 'polite');
    announcement.setAttribute('aria-atomic', 'true');
    announcement.classList.add('sr-only');
    announcement.textContent = message;
    
    document.body.appendChild(announcement);
    
    setTimeout(() => {
        if (announcement.parentNode) {
            announcement.parentNode.removeChild(announcement);
        }
    }, 3000);
}

/**
 * Vérification des préférences système
 */
function checkSystemPreferences() {
    if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
        document.body.classList.add('reduce-motion');
    }
}

/**
 * Interactions avec les cartes (page d'accueil uniquement)
 */
function initCardInteractions() {
    const cards = document.querySelectorAll('.card');
    
    if (cards.length === 0) return;
    
    cards.forEach(card => {
        card.setAttribute('tabindex', '0');
        
        card.addEventListener('keydown', function(event) {
            if (event.key === 'Enter') {
                const link = this.querySelector('.card-link');
                if (link) {
                    window.location.href = link.getAttribute('href');
                }
            }
        });
    });
}

/**
 * Initialisation de la validation des formulaires
 */
function initFormValidation() {
    const forms = document.querySelectorAll('.main-form');
    
    if (forms.length === 0) return;
    
    forms.forEach(form => {
        const inputs = form.querySelectorAll('input[required], select[required]');
        
        inputs.forEach(input => {
            input.addEventListener('blur', function() {
                validateField(this);
            });
            
            input.addEventListener('input', function() {
                if (this.classList.contains('input-error')) {
                    validateField(this);
                }
            });
        });
    });
}

/**
 * Validation d'un champ individuel
 */
function validateField(field) {
    if (!field) return true;
    
    const value = field.value.trim();
    let isValid = true;
    
    field.classList.remove('input-error', 'input-valid');
    
    if (field.hasAttribute('required') && !value) {
        field.classList.add('input-error');
        isValid = false;
    }
    
    if (value && field.hasAttribute('minlength')) {
        const minLength = parseInt(field.getAttribute('minlength'));
        if (value.length < minLength) {
            field.classList.add('input-error');
            isValid = false;
        }
    }
    
    if (value && field.hasAttribute('pattern')) {
        try {
            const pattern = new RegExp(field.getAttribute('pattern'));
            if (!pattern.test(value)) {
                field.classList.add('input-error');
                isValid = false;
            }
        } catch (e) {
            // Pattern invalide, ignorer
        }
    }
    
    if (isValid && value) {
        field.classList.add('input-valid');
    }
    
    return isValid;
}

// SUPPRESSION TOTALE du gestionnaire d'erreurs global
// Plus aucun message d'erreur ne sera affiché à l'utilisateur