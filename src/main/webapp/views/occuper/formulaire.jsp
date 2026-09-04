<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Formulaire de gestion des occupations">
    <title>
        <c:choose>
            <c:when test="${not empty occuper}">Modifier l'Occupation</c:when>
            <c:otherwise>Ajouter une Occupation</c:otherwise>
        </c:choose>
        - Gestion Salles
    </title>
    
    <!-- Styles CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/accessibility.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/form.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/occupation.css">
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
                        <c:when test="${not empty occuper}">✏️</c:when>
                        <c:otherwise>➕</c:otherwise>
                    </c:choose>
                </span>
                <c:choose>
                    <c:when test="${not empty occuper}">Modifier l'Occupation</c:when>
                    <c:otherwise>Ajouter une Occupation</c:otherwise>
                </c:choose>
            </h1>
            <p class="app-subtitle">
                <c:choose>
                    <c:when test="${not empty occuper}">
                        Modification de l'occupation du ${occuper.id.date}
                    </c:when>
                    <c:otherwise>
                        Planifiez une nouvelle occupation de salle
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
                    <a href="${pageContext.request.contextPath}/occuper?action=liste">
                        <span aria-hidden="true">📅</span> Occupations
                    </a>
                </li>
                <li class="breadcrumb-item active" aria-current="page">
                    <c:choose>
                        <c:when test="${not empty occuper}">Modification</c:when>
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
                            <c:when test="${not empty occuper}">
                                <span aria-hidden="true">📝</span> Formulaire de modification
                            </c:when>
                            <c:otherwise>
                                <span aria-hidden="true">📋</span> Nouvelle occupation
                            </c:otherwise>
                        </c:choose>
                    </h2>
                    
                    <!-- Alerte occupation libérée -->
                    <c:if test="${occuper != null && occuper.libere}">
                        <div class="alert alert-warning" role="alert">
                            <span aria-hidden="true">⚠️</span>
                            <strong>Attention :</strong> Cette occupation est libérée et ne peut plus être modifiée.
                        </div>
                    </c:if>
                    
                    <!-- Messages d'erreur -->
                    <div id="error-messages" class="error-container" role="alert" style="display: none;">
                    </div>
                    
                    <!-- Affichage des erreurs serveur -->
                    <c:if test="${not empty error}">
                        <div class="error-container" role="alert">
                            <p class="error-message">⚠️ ${error}</p>
                            <c:if test="${not empty conflicts}">
                                <div class="conflicts-list">
                                    <p class="conflicts-title">Occupations en conflit :</p>
                                    <c:forEach var="c" items="${conflicts}">
                                        <p class="conflict-item">
                                            - ${c.prof.nom} ${c.prof.prenom} 
                                            (${c.id.heureDebut} à ${c.id.heureFin})
                                        </p>
                                    </c:forEach>
                                </div>
                            </c:if>
                        </div>
                    </c:if>
                    
                    <!-- Formulaire -->
                    <form action="${pageContext.request.contextPath}/occuper" 
                          method="post" 
                          id="occupationForm"
                          class="main-form"
                          novalidate>
                        
                        <!-- Action cachée -->
                        <c:choose>
                            <c:when test="${not empty occuper}">
                                <input type="hidden" name="action" value="modifier"/>
                                <input type="hidden" name="originalCodeProf" value="${occuper.prof.codeprof}" />
                                <input type="hidden" name="originalCodeSal" value="${occuper.salle.codesal}" />
                                <input type="hidden" name="originalDate" value="${occuper.id.date}" />
                                <input type="hidden" name="originalHeureDebut" value="${occuper.id.heureDebut}" />
                                <input type="hidden" name="originalHeureFin" value="${occuper.id.heureFin}" />
                            </c:when>
                            <c:otherwise>
                                <input type="hidden" name="action" value="ajouter"/>
                            </c:otherwise>
                        </c:choose>
                        
                        <!-- Sélection du Professeur -->
                        <div class="form-group">
                            <label for="codeprof" class="form-label">
                                <span aria-hidden="true">👨‍🏫</span>
                                Professeur
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <select id="codeprof"
                                    name="codeprof"
                                    class="form-select"
                                    required
                                    aria-required="true"
                                    aria-describedby="prof-help">
                                <option value="">-- Sélectionnez un professeur --</option>
                                <c:forEach var="p" items="${profs}">
                                    <option value="${p.codeprof}" 
                                            <c:if test="${occuper != null && occuper.prof.codeprof == p.codeprof}">selected</c:if>>
                                        ${p.nom} ${p.prenom} (${p.grade})
                                    </option>
                                </c:forEach>
                            </select>
                            <small id="prof-help" class="form-help">
                                Choisissez le professeur qui occupera la salle
                            </small>
                            <div class="error-feedback" role="alert">
                                Veuillez sélectionner un professeur
                            </div>
                        </div>
                        
                        <!-- Sélection de la Salle -->
                        <div class="form-group">
                            <label for="codesal" class="form-label">
                                <span aria-hidden="true">🏢</span>
                                Salle
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <select id="codesal"
                                    name="codesal"
                                    class="form-select"
                                    required
                                    aria-required="true"
                                    aria-describedby="salle-help">
                                <option value="">-- Sélectionnez une salle --</option>
                                <c:forEach var="s" items="${salles}">
                                    <option value="${s.codesal}" 
                                            <c:if test="${occuper != null && occuper.salle.codesal == s.codesal}">selected</c:if>>
                                        ${s.codesal} - ${s.designation}
                                    </option>
                                </c:forEach>
                            </select>
                            <small id="salle-help" class="form-help">
                                Sélectionnez la salle à occuper
                            </small>
                            <div class="error-feedback" role="alert">
                                Veuillez sélectionner une salle
                            </div>
                        </div>
                        
                        <!-- Date -->
                        <div class="form-group">
                            <label for="date" class="form-label">
                                <span aria-hidden="true">📅</span>
                                Date
                                <span class="required" aria-label="Champ obligatoire">*</span>
                            </label>
                            <input type="date" 
                                   id="date"
                                   name="date"
                                   class="form-input"
                                   value="${occuper != null ? occuper.id.date : ''}"
                                   required
                                   aria-required="true"
                                   aria-describedby="date-help"
                                   <c:if test="${occuper != null && occuper.libere}">disabled</c:if>>
                            <small id="date-help" class="form-help">
                                Sélectionnez la date de l'occupation
                            </small>
                            <div class="error-feedback" role="alert">
                                La date est obligatoire
                            </div>
                        </div>
                        
                        <!-- Horaires -->
                        <div class="time-group">
                            <div class="form-group">
                                <label for="heureDebut" class="form-label">
                                    <span aria-hidden="true">🕐</span>
                                    Heure de début
                                    <span class="required" aria-label="Champ obligatoire">*</span>
                                </label>
                                <input type="time" 
                                       id="heureDebut"
                                       name="heureDebut"
                                       class="form-input"
                                       value="${occuper != null ? occuper.id.heureDebut : ''}"
                                       required
                                       aria-required="true"
                                       aria-describedby="debut-help"
                                       <c:if test="${occuper != null && occuper.libere}">disabled</c:if>>
                                <small id="debut-help" class="form-help">
                                    Heure de début (ex: 08:00)
                                </small>
                                <div class="error-feedback" role="alert">
                                    L'heure de début est obligatoire
                                </div>
                            </div>
                            
                            <div class="time-separator-vertical">
                                <span aria-hidden="true">→</span>
                            </div>
                            
                            <div class="form-group">
                                <label for="heureFin" class="form-label">
                                    <span aria-hidden="true">🕑</span>
                                    Heure de fin
                                    <span class="required" aria-label="Champ obligatoire">*</span>
                                </label>
                                <input type="time" 
                                       id="heureFin"
                                       name="heureFin"
                                       class="form-input"
                                       value="${occuper != null ? occuper.id.heureFin : ''}"
                                       required
                                       aria-required="true"
                                       aria-describedby="fin-help"
                                       <c:if test="${occuper != null && occuper.libere}">disabled</c:if>>
                                <small id="fin-help" class="form-help">
                                    Heure de fin (doit être après l'heure de début)
                                </small>
                                <div class="error-feedback" role="alert">
                                    L'heure de fin est obligatoire
                                </div>
                            </div>
                        </div>
                        
                        <!-- Résumé de l'occupation -->
                        <div class="occupation-summary" aria-label="Résumé de l'occupation">
                            <h3 class="summary-title">Résumé de l'occupation</h3>
                            <div class="summary-content">
                                <p id="summary-prof">👨‍🏫 <strong>Professeur :</strong> <span>-</span></p>
                                <p id="summary-salle">🏢 <strong>Salle :</strong> <span>-</span></p>
                                <p id="summary-date">📅 <strong>Date :</strong> <span>-</span></p>
                                <p id="summary-horaires">🕐 <strong>Horaires :</strong> <span>-</span></p>
                            </div>
                        </div>
                        
                        <!-- Option de libération -->
                        <div class="form-group">
                            <div class="checkbox-group">
                                <input type="hidden" name="libere" value="false" />
                                <input type="checkbox" 
                                       id="libere"
                                       name="libere"
                                       value="true"
                                       class="form-checkbox"
                                       <c:if test="${occuper != null && occuper.libere}">checked disabled</c:if>
                                       <c:if test="${occuper == null || !occuper.libere}">onchange="handleLiberationToggle(this)"</c:if>>
                                <label for="libere" class="checkbox-label">
                                    <span aria-hidden="true">🔓</span>
                                    Libérer cette occupation
                                </label>
                            </div>
                            <small class="form-help">
                                <c:choose>
                                    <c:when test="${occuper != null && occuper.libere}">
                                        Cette occupation est déjà libérée
                                    </c:when>
                                    <c:otherwise>
                                        Une fois libérée, l'occupation ne pourra plus être modifiée
                                    </c:otherwise>
                                </c:choose>
                            </small>
                        </div>
                        
                        <!-- Boutons d'action -->
                        <div class="form-actions">
                            <button type="submit" 
                                    class="btn btn-primary btn-submit"
                                    <c:if test="${occuper != null && occuper.libere}">disabled</c:if>>
                                <span aria-hidden="true">💾</span>
                                <c:choose>
                                    <c:when test="${not empty occuper}">Enregistrer les modifications</c:when>
                                    <c:otherwise>Planifier l'occupation</c:otherwise>
                                </c:choose>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/occuper?action=liste" 
                               class="btn btn-secondary btn-cancel">
                                <span aria-hidden="true">❌</span>
                                Annuler
                            </a>
                            
                            <button type="reset" 
                                    class="btn btn-outline btn-reset"
                                    <c:if test="${occuper != null && occuper.libere}">disabled</c:if>>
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
    <script src="${pageContext.request.contextPath}/js/occupation.js" defer></script>
    
    <script>
        // Mise à jour du résumé en temps réel
        document.addEventListener('DOMContentLoaded', function() {
            updateOccupationSummary();
            
            // Écouteurs d'événements pour mise à jour du résumé
            document.getElementById('codeprof').addEventListener('change', updateOccupationSummary);
            document.getElementById('codesal').addEventListener('change', updateOccupationSummary);
            document.getElementById('date').addEventListener('change', updateOccupationSummary);
            document.getElementById('heureDebut').addEventListener('input', updateOccupationSummary);
            document.getElementById('heureFin').addEventListener('input', updateOccupationSummary);
            
            // Validation des horaires
            document.getElementById('heureFin').addEventListener('change', function() {
                const debut = document.getElementById('heureDebut').value;
                const fin = this.value;
                
                if (debut && fin && fin <= debut) {
                    alert('L\'heure de fin doit être après l\'heure de début.');
                    this.value = '';
                }
            });
        });
    </script>
</body>
</html>