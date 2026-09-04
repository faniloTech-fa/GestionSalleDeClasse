<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Liste des salles de classe">
    <title>Liste des Salles - Gestion Salles</title>
    
    <!-- Styles CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/accessibility.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/table.css">
</head>
<body>
    <!-- Lien d'évitement -->
    <a href="#main-content" class="skip-link">Aller au contenu principal</a>
    
    <!-- En-tête -->
    <header role="banner" class="main-header">
        <div class="container">
            <h1 class="app-title">
                <span class="icon" aria-hidden="true">🏢</span>
                Liste des Salles
            </h1>
            <p class="app-subtitle">Gérez les salles de classe disponibles</p>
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
                <li class="breadcrumb-item active" aria-current="page">
                    Salles
                </li>
            </ol>
        </div>
    </nav>

    <!-- Contenu principal -->
    <main id="main-content" role="main" class="main-content">
        <div class="container">
            
            <!-- Barre d'actions -->
            <section aria-label="Actions" class="action-bar">
                <div class="action-bar-content">
                    <a href="${pageContext.request.contextPath}/salle?action=formulaireAjouter" 
                       class="btn btn-primary" 
                       aria-label="Ajouter une nouvelle salle">
                        <span aria-hidden="true">➕</span>
                        Ajouter une Salle
                    </a>
                    
                    <div class="search-box">
                        <label for="searchSalle" class="search-label">
                            <span aria-hidden="true">🔍</span>
                            Rechercher :
                        </label>
                        <input 
                            type="text" 
                            id="searchSalle" 
                            class="search-input"
                            placeholder="Rechercher par code ou désignation..." 
                            oninput="filterTable('searchSalle', '#salleTable')"
                            aria-label="Rechercher une salle par code ou désignation"
                        >
                        <button class="btn-clear-search" 
                                onclick="clearSearch('searchSalle', '#salleTable')"
                                aria-label="Effacer la recherche"
                                title="Effacer la recherche">
                            ✕
                        </button>
                    </div>
                </div>
            </section>

            <!-- Compteur de résultats -->
            <div class="results-counter" aria-live="polite">
                <span id="resultCount">${salles.size()}</span> salle(s) trouvée(s)
            </div>

            <!-- Tableau des salles -->
            <div class="table-container" role="region" aria-label="Liste des salles" tabindex="0">
                <table id="salleTable" class="data-table">
                    <caption class="sr-only">Liste des salles avec leurs informations</caption>
                    <thead>
                        <tr>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(0)" aria-label="Trier par code">
                                    Code <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(1)" aria-label="Trier par désignation">
                                    Désignation <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty salles}">
                                <tr>
                                    <td colspan="3" class="empty-state">
                                        <div class="empty-message">
                                            <span aria-hidden="true" class="empty-icon">📭</span>
                                            <p>Aucune salle trouvée</p>
                                            <a href="${pageContext.request.contextPath}/salle?action=formulaireAjouter" 
                                               class="btn btn-secondary">
                                                Ajouter la première salle
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="s" items="${salles}">
                                    <tr class="table-row">
                                        <td>
                                            <span class="badge-code">${s.codesal}</span>
                                        </td>
                                        <td>
                                            <span class="designation-text">${s.designation}</span>
                                        </td>
                                        <td class="actions-cell">
                                            <a href="${pageContext.request.contextPath}/salle?action=formulaireModifier&codesal=${s.codesal}"
                                               class="btn-action btn-edit"
                                               title="Modifier ${s.designation}"
                                               aria-label="Modifier la salle ${s.designation}">
                                                <span aria-hidden="true">✏️</span>
                                                Modifier
                                            </a>
                                            <a href="${pageContext.request.contextPath}/salle?action=supprimer&codesal=${s.codesal}"
                                               class="btn-action btn-delete"
                                               title="Supprimer ${s.designation}"
                                               aria-label="Supprimer la salle ${s.designation}"
                                               onclick="return confirmDeleteSalle('${s.designation}')">
                                                <span aria-hidden="true">🗑️</span>
                                                Supprimer
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>

            <!-- Pagination -->
            <nav aria-label="Pagination" class="pagination">
                <button class="btn-page" disabled aria-label="Page précédente">← Précédent</button>
                <span class="page-info">Page 1 sur 1</span>
                <button class="btn-page" disabled aria-label="Page suivante">Suivant →</button>
            </nav>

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
    <script src="${pageContext.request.contextPath}/js/table.js" defer></script>
    <script src="${pageContext.request.contextPath}/js/search.js" defer></script>
    
    <script>
        function confirmDeleteSalle(designation) {
            return confirm(`Êtes-vous sûr de vouloir supprimer la salle "${designation}" ?\n\nCette action est irréversible.`);
        }
    </script>
</body>
</html>