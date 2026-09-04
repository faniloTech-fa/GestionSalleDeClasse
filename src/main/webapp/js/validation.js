/**
 * Système de validation des formulaires
 * Critères ergonomiques : prévention et correction des erreurs
 */

class FormValidator {
    constructor() {
        this.errors = [];
        this.validatedFields = new Set();
    }
    
    /**
     * Validation d'un champ requis
     */
    validateRequired(value, fieldName) {
        if (!value || value.trim() === '') {
            this.errors.push(`Le champ "${fieldName}" est obligatoire.`);
            return false;
        }
        return true;
    }
    
    /**
     * Validation de longueur minimale
     */
    validateMinLength(value, fieldName, min) {
        if (value.length < min) {
            this.errors.push(`"${fieldName}" doit contenir au moins ${min} caractères.`);
            return false;
        }
        return true;
    }
    
    /**
     * Validation de longueur maximale
     */
    validateMaxLength(value, fieldName, max) {
        if (value.length > max) {
            this.errors.push(`"${fieldName}" ne doit pas dépasser ${max} caractères.`);
            return false;
        }
        return true;
    }
    
    /**
     * Afficher les erreurs
     */
    displayErrors() {
        const errorContainer = document.getElementById('error-messages');
        if (errorContainer && this.errors.length > 0) {
            errorContainer.innerHTML = this.errors
                .map(error => `<p class="error-message" role="alert">⚠️ ${error}</p>`)
                .join('');
            errorContainer.style.display = 'block';
            errorContainer.focus();
            
            // Faire défiler jusqu'aux erreurs
            errorContainer.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    }
    
    /**
     * Effacer les erreurs
     */
    clearErrors() {
        this.errors = [];
        const errorContainer = document.getElementById('error-messages');
        if (errorContainer) {
            errorContainer.innerHTML = '';
            errorContainer.style.display = 'none';
        }
    }
}

/**
 * Validation d'un champ individuel
 */
function validateField(field) {
    const value = field.value.trim();
    
    // Supprimer les classes de validation précédentes
    field.classList.remove('valid', 'invalid');
    
    if (field.hasAttribute('required') && !value) {
        field.classList.add('invalid');
        return false;
    }
    
    if (value && field.hasAttribute('minlength')) {
        const minLength = parseInt(field.getAttribute('minlength'));
        if (value.length < minLength) {
            field.classList.add('invalid');
            return false;
        }
    }
    
    if (value && field.hasAttribute('pattern')) {
        const pattern = new RegExp(field.getAttribute('pattern'));
        if (!pattern.test(value)) {
            field.classList.add('invalid');
            return false;
        }
    }
    
    field.classList.add('valid');
    return true;
}

/**
 * Validation du formulaire professeur
 */
function validateProfForm() {
    const validator = new FormValidator();
    validator.clearErrors();
    
    const nom = document.getElementById('nom');
    const prenom = document.getElementById('prenom');
    const grade = document.getElementById('grade');
    
    // Validation du nom
    if (nom && !nom.value.trim()) {
        validator.errors.push('Le nom du professeur est obligatoire.');
    } else if (nom && nom.value.trim().length < 2) {
        validator.errors.push('Le nom doit contenir au moins 2 caractères.');
    }
    
    // Validation du prénom
    if (prenom && !prenom.value.trim()) {
        validator.errors.push('Le prénom du professeur est obligatoire.');
    } else if (prenom && prenom.value.trim().length < 2) {
        validator.errors.push('Le prénom doit contenir au moins 2 caractères.');
    }
    
    // Validation du grade
    if (grade && !grade.value) {
        validator.errors.push('Veuillez sélectionner un grade.');
    }
    
    if (validator.errors.length > 0) {
        validator.displayErrors();
        return false;
    }
    
    return true;
}

/**
 * Validation du formulaire salle
 */
function validateSalleForm() {
    const validator = new FormValidator();
    validator.clearErrors();
    
    const designation = document.getElementById('designation');
    
    // Validation de la désignation
    if (designation && !designation.value.trim()) {
        validator.errors.push('La désignation de la salle est obligatoire.');
    } else if (designation && designation.value.trim().length < 3) {
        validator.errors.push('La désignation doit contenir au moins 3 caractères.');
    }
    
    if (validator.errors.length > 0) {
        validator.displayErrors();
        return false;
    }
    
    return true;
}

// Export pour utilisation globale
window.FormValidator = FormValidator;
window.validateField = validateField;
window.validateProfForm = validateProfForm;
window.validateSalleForm = validateSalleForm;