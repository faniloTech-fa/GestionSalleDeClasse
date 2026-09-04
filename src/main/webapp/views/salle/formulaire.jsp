<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Formulaire de gestion des salles">
    <title>
        <c:choose>
            <c:when test="${salle != null}">Modifier la Salle</c:when>
            <c:otherwise>Ajouter une Salle</c:otherwise>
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
                        <c:when test="${salle != null}">✏️</c:when>
                        <c:otherwise>➕</c:otherwise>
                    </c:choose>
                </span>
                <c:choose>
                    <c:when test="${salle != null}">Modifier la Salle</c:when>
                    <c:otherwise>Ajouter une Salle</c:otherwise>
                </c:choose>
            </h1>
            <p class="app-subtitle">
                <c:choose>
                    <c:when test="${salle != null}">
                        Modification de la salle ${salle.designation}
                    </c:when>
                    <c:otherwise>
                        Remplissez le formulaire pour ajouter une nouvelle salle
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
                    <a href="${pageContext.request.contextPath}/salle?action=liste">
                        <span aria-hidden="true">🏢</span> Salles
                    </a>
                </li>
                <li class="breadcrumb-item active" aria-current="page">
                    <c:choose>
                        <c:when test="${salle != null}">Modification</c:when>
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
                            <c:when test="${salle != null}">
                                <span aria-hidden="true">📝</span> Formulaire de modification
                            </c:when>
                            <c:otherwise>
                                <span aria-hidden="true">📋</span> Nouvelle salle
                            </c:otherwise>
                        </c:choose>
                    </h2>
                    
                    <!-- Messages d'erreur -->
                    <div id="error-messages" class="error-container" role="alert" style="display: none;">
                    </div>
                    
                    <!-- Formulaire -->
                    <form action="${pageContext.request.contextPath}/salle" 
                          method="post" 
                          id="salleForm"
                          class="main-form"
                          novalidate>
                        
                        <!-- Action cachée -->
                        <input type="hidden" name="action" 
                               value="${salle != null ? 'modifier' : 'ajouter'}"/>
                        
                        <!-- Champ Code Salle -->
                        <c:choose>
                            <c:when test="${salle != null}">
                                <div class="form-group">
                                    <label for="codesal" class="form-label">
                                        <span aria-hidden="true">🔢</span>
                                        Code Salle
                                    </label>
                                    <div class="input-with-prefix">
                                        <span class="input-prefix">SALL-</span>
                                        <input type="text" 
                                               id="codesal"
                                               name="codesal"
                                               class="form-input"
                                               value="${fn:replace(salle.codesal,'SALL-','')}"
                                               placeholder="Ex: A101"
                                               pattern="[A-Za-z0-9\-]+"
                                               title="Lettres, chiffres et tirets uniquement">
                                    </div>
                                    <input type="hidden" name="originalCode" value="${salle.codesal}" />
                                    <small class="form-help">Le code est généré automatiquement au format SALL-XXX</small>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <input type="hidden" name="codesal" value="" />
                            </c:otherwise>
                        </c:choose>
                        
                        <!-- Champ Désignation -->
                        <div class="form-group">
                            <label for="designation" class="form-label">
                                <span aria-hidden="true">🏫</span>
                                Désignation
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <input type="text" 
                                   id="designation"
                                   name="designation"
                                   class="form-input"
                                   value="${salle != null ? salle.designation : ''}"
                                   required
                                   placeholder="Ex: Salle de cours A"
                                   minlength="3"
                                   maxlength="200"
                                   aria-required="true"
                                   aria-describedby="designation-help">
                            <small id="designation-help" class="form-help">
                                La désignation doit contenir entre 3 et 200 caractères
                            </small>
                            <div class="error-feedback" role="alert">
                                La désignation est obligatoire (minimum 3 caractères)
                            </div>
                        </div>
                        
                        <!-- Résumé des informations -->
                        <c:if test="${salle != null}">
                            <div class="info-box" aria-label="Informations actuelles">
                                <h3 class="info-title">Informations actuelles</h3>
                                <div class="info-grid">
                                    <div class="info-item">
                                        <span class="info-label">Code :</span>
                                        <span class="info-value">${salle.codesal}</span>
                                    </div>
                                    <div class="info-item">
                                        <span class="info-label">Désignation actuelle :</span>
                                        <span class="info-value">${salle.designation}</span>
                                    </div>
                                </div>
                            </div>
                        </c:if>
                        
                        <!-- Boutons d'action -->
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary btn-submit">
                                <span aria-hidden="true">
                                    <c:choose>
                                        <c:when test="${salle != null}">💾</c:when>
                                        <c:otherwise>✅</c:otherwise>
                                    </c:choose>
                                </span>
                                <c:choose>
                                    <c:when test="${salle != null}">Enregistrer les modifications</c:when>
                                    <c:otherwise>Ajouter la salle</c:otherwise>
                                </c:choose>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/salle?action=liste" 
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
        document.addEventListener('DOMContentLoaded', function() {
            const form = document.getElementById('salleForm');
            
            form.addEventListener('submit', function(event) {
                if (!validateSalleForm()) {
                    event.preventDefault();
                }
            });
            
            // Validation en temps réel
            const inputs = form.querySelectorAll('input[required]');
            inputs.forEach(input => {
                input.addEventListener('input', function() {
                    validateField(this);
                });
                
                input.addEventListener('blur', function() {
                    validateField(this);
                });
            });
        });
    </script>
</body>
</html>