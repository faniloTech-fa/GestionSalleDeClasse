<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Formulaire de gestion des professeurs">
    <title>
        <c:choose>
            <c:when test="${prof != null}">Modifier le Professeur</c:when>
            <c:otherwise>Ajouter un Professeur</c:otherwise>
        </c:choose>
        - Gestion Salles
    </title>
    
    <!-- Styles CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/accessibility.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/form.css">
</head>
<body>
    <!-- Lien d'évitement -->
    <a href="#main-content" class="skip-link">Aller au contenu principal</a>
    
    <!-- En-tête -->
    <header role="banner" class="main-header">
        <div class="container">
            <h1 class="app-title">
                <span class="icon" aria-hidden="true">
                    <c:choose>
                        <c:when test="${prof != null}">✏️</c:when>
                        <c:otherwise>➕</c:otherwise>
                    </c:choose>
                </span>
                <c:choose>
                    <c:when test="${prof != null}">Modifier le Professeur</c:when>
                    <c:otherwise>Ajouter un Professeur</c:otherwise>
                </c:choose>
            </h1>
            <p class="app-subtitle">
                <c:choose>
                    <c:when test="${prof != null}">
                        Modification des informations de ${prof.prenom} ${prof.nom}
                    </c:when>
                    <c:otherwise>
                        Remplissez le formulaire pour ajouter un nouveau professeur
                    </c:otherwise>
                </c:choose>
            </p>
        </div>
    </header>

    <!-- Fil d'Ariane -->
    <nav aria-label="Fil d'Ariane" class="breadcrumb">
        <div class="container">
            <ol class="breadcrumb-list">
                <li class="breadcrumb-item">
                    <a href="${pageContext.request.contextPath}/index.jsp">
                        <span aria-hidden="true">🏠</span> Accueil
                    </a>
                </li>
                <li class="breadcrumb-item">
                    <a href="${pageContext.request.contextPath}/prof?action=liste">
                        <span aria-hidden="true">👨‍🏫</span> Professeurs
                    </a>
                </li>
                <li class="breadcrumb-item active" aria-current="page">
                    <c:choose>
                        <c:when test="${prof != null}">Modification</c:when>
                        <c:otherwise>Ajout</c:otherwise>
                    </c:choose>
                </li>
            </ol>
        </div>
    </nav>

    <!-- Contenu principal -->
    <main id="main-content" role="main" class="main-content">
        <div class="container">
            <div class="form-container">
                
                <!-- Carte du formulaire -->
                <section aria-labelledby="form-heading" class="form-card">
                    <h2 id="form-heading" class="form-title">
                        <c:choose>
                            <c:when test="${prof != null}">
                                <span aria-hidden="true">📝</span> Formulaire de modification
                            </c:when>
                            <c:otherwise>
                                <span aria-hidden="true">📋</span> Nouveau professeur
                            </c:otherwise>
                        </c:choose>
                    </h2>
                    
                    <!-- Messages d'erreur -->
                    <div id="error-messages" class="error-container" role="alert" style="display: none;">
                        <!-- Les erreurs s'afficheront ici -->
                    </div>
                    
                    <!-- Formulaire -->
                    <form action="${pageContext.request.contextPath}/prof" 
                          method="post" 
                          id="profForm"
                          class="main-form"
                          novalidate>
                        
                        <!-- Action cachée -->
                        <input type="hidden" name="action" 
                               value="${prof != null ? 'modifier' : 'ajouter'}"/>
                        
                        <!-- Champ Code Professeur -->
                        <c:choose>
                            <c:when test="${prof != null}">
                                <div class="form-group">
                                    <label for="codeprof" class="form-label">
                                        <span aria-hidden="true">🔢</span>
                                        Code Professeur
                                    </label>
                                    <div class="input-with-prefix">
                                        <span class="input-prefix">PROF-</span>
                                        <input type="text" 
                                               id="codeprof"
                                               name="codeprof"
                                               class="form-input"
                                               value="${fn:replace(prof.codeprof,'PROF-','')}"
                                               placeholder="Ex: 001"
                                               pattern="[A-Za-z0-9\-]+"
                                               title="Lettres, chiffres et tirets uniquement">
                                    </div>
                                    <input type="hidden" name="originalCode" value="${prof.codeprof}" />
                                    <small class="form-help">Le code est généré automatiquement au format PROF-XXX</small>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <input type="hidden" name="codeprof" value="" />
                            </c:otherwise>
                        </c:choose>
                        
                        <!-- Champ Nom -->
                        <div class="form-group">
                            <label for="nom" class="form-label">
                                <span aria-hidden="true">👤</span>
                                Nom
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <input type="text" 
                                   id="nom"
                                   name="nom"
                                   class="form-input"
                                   value="${prof != null ? prof.nom : ''}"
                                   required
                                   placeholder="Ex: Dupont"
                                   minlength="2"
                                   maxlength="100"
                                   aria-required="true"
                                   aria-describedby="nom-help">
                            <small id="nom-help" class="form-help">
                                Le nom doit contenir entre 2 et 100 caractères
                            </small>
                            <div class="error-feedback" role="alert">
                                Le nom est obligatoire (minimum 2 caractères)
                            </div>
                        </div>
                        
                        <!-- Champ Prénom -->
                        <div class="form-group">
                            <label for="prenom" class="form-label">
                                <span aria-hidden="true">👤</span>
                                Prénom
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <input type="text" 
                                   id="prenom"
                                   name="prenom"
                                   class="form-input"
                                   value="${prof != null ? prof.prenom : ''}"
                                   required
                                   placeholder="Ex: Jean"
                                   minlength="2"
                                   maxlength="100"
                                   aria-required="true"
                                   aria-describedby="prenom-help">
                            <small id="prenom-help" class="form-help">
                                Le prénom doit contenir entre 2 et 100 caractères
                            </small>
                            <div class="error-feedback" role="alert">
                                Le prénom est obligatoire (minimum 2 caractères)
                            </div>
                        </div>
                        
                        <!-- Champ Grade -->
                        <c:set var="isOtherGrade" value="${prof != null && prof.grade != 'Professeur' && prof.grade != 'Maitre de conférence' && prof.grade != 'Assistant' && prof.grade != 'Vacataire'}" />
                        <div class="form-group">
                            <label for="grade" class="form-label">
                                <span aria-hidden="true">🎓</span>
                                Grade
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <select id="grade"
                                    name="grade"
                                    class="form-select"
                                    required
                                    aria-required="true"
                                    aria-describedby="grade-help">
                                <option value="">Sélectionnez un grade</option>
                                <option value="Professeur" ${prof != null && prof.grade == 'Professeur' ? 'selected' : ''}>
                                    Professeur
                                </option>
                                <option value="Maitre de conférence" ${prof != null && prof.grade == 'Maitre de conférence' ? 'selected' : ''}>
                                    Maître de conférence
                                </option>
                                <option value="Assistant" ${prof != null && prof.grade == 'Assistant' ? 'selected' : ''}>
                                    Assistant
                                </option>
                                <option value="Vacataire" ${prof != null && prof.grade == 'Vacataire' ? 'selected' : ''}>
                                    Vacataire
                                </option>
                                <option value="Autre" ${isOtherGrade ? 'selected' : ''}>Autre</option>
                            </select>
                            <small id="grade-help" class="form-help">
                                Sélectionnez le grade du professeur
                            </small>
                            <div class="error-feedback" role="alert">
                                Veuillez sélectionner un grade
                            </div>

                            <!-- Champ 'Autre' (affiché uniquement si sélectionné) -->
                            <c:choose>
                                <c:when test="${isOtherGrade}">
                                    <div id="grade-other-group" style="margin-top:8px;">
                                </c:when>
                                <c:otherwise>
                                    <div id="grade-other-group" style="display:none;margin-top:8px;">
                                </c:otherwise>
                            </c:choose>
                                <label for="gradeOther" class="form-label">Autre grade</label>
                                <input type="text" id="gradeOther" name="gradeOther" class="form-input" value="${isOtherGrade ? prof.grade : ''}" placeholder="Précisez le grade" />
                                <small class="form-help">Précisez le grade si 'Autre' est sélectionné</small>
                            </div>
                        </div>
                        
                        <!-- Résumé des informations -->
                        <c:if test="${prof != null}">
                            <div class="info-box" aria-label="Informations actuelles">
                                <h3 class="info-title">Informations actuelles</h3>
                                <div class="info-grid">
                                    <div class="info-item">
                                        <span class="info-label">Code :</span>
                                        <span class="info-value">${prof.codeprof}</span>
                                    </div>
                                    <div class="info-item">
                                        <span class="info-label">Nom complet :</span>
                                        <span class="info-value">${prof.prenom} ${prof.nom}</span>
                                    </div>
                                    <div class="info-item">
                                        <span class="info-label">Grade actuel :</span>
                                        <span class="info-value">${prof.grade}</span>
                                    </div>
                                </div>
                            </div>
                        </c:if>
                        
                        <!-- Boutons d'action -->
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary btn-submit">
                                <span aria-hidden="true">
                                    <c:choose>
                                        <c:when test="${prof != null}">💾</c:when>
                                        <c:otherwise>✅</c:otherwise>
                                    </c:choose>
                                </span>
                                <c:choose>
                                    <c:when test="${prof != null}">Enregistrer les modifications</c:when>
                                    <c:otherwise>Ajouter le professeur</c:otherwise>
                                </c:choose>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/prof?action=liste" 
                               class="btn btn-secondary btn-cancel">
                                <span aria-hidden="true">❌</span>
                                Annuler
                            </a>
                            
                            <button type="reset" class="btn btn-outline btn-reset">
                                <span aria-hidden="true">🔄</span>
                                Réinitialiser
                            </button>
                        </div>
                        
                    </form>
                </section>
                
            </div>
        </div>
    </main>

    <!-- Pied de page -->
    <footer role="contentinfo" class="main-footer">
        <div class="container">
            <p>&copy; 2026 - Application de Gestion des Salles de Classe</p>
        </div>
    </footer>

    <!-- Scripts JavaScript -->
    <script src="${pageContext.request.contextPath}/js/main.js" defer></script>
    <script src="${pageContext.request.contextPath}/js/validation.js" defer></script>
    
    <script>
        // Validation en temps réel
        document.addEventListener('DOMContentLoaded', function() {
            const form = document.getElementById('profForm');
            
            form.addEventListener('submit', function(event) {
                if (!validateProfForm()) {
                    event.preventDefault();
                }
            });
            
            // Validation en temps réel des champs
            const inputs = form.querySelectorAll('input[required], select[required]');
            inputs.forEach(input => {
                input.addEventListener('input', function() {
                    validateField(this);
                });
                
                input.addEventListener('blur', function() {
                    validateField(this);
                });
            });

            // Toggle pour le champ 'Autre' du grade
            const gradeSelect = document.getElementById('grade');
            const gradeOtherGroup = document.getElementById('grade-other-group');
            const gradeOtherInput = document.getElementById('gradeOther');
            if (gradeSelect && gradeOtherGroup && gradeOtherInput) {
                function updateGradeOther() {
                    if (gradeSelect.value === 'Autre') {
                        gradeOtherGroup.style.display = '';
                        gradeOtherInput.required = true;
                    } else {
                        gradeOtherGroup.style.display = 'none';
                        gradeOtherInput.required = false;
                    }
                }
                gradeSelect.addEventListener('change', updateGradeOther);
                updateGradeOther();
            }
        });
    </script>
</body>
</html>