<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Liste des professeurs - Gestion des salles de classe">
    <title>Liste des Professeurs - Gestion Salles</title>
    
    <!-- Styles CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/accessibility.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/table.css">
</head>
<body>
    <!-- Lien d'évitement pour navigation clavier -->
    <a href="#main-content" class="skip-link">Aller au contenu principal</a>
    
    <!-- En-tête -->
    <header role="banner" class="main-header">
        <div class="container">
            <h1 class="app-title">
                <span class="icon" aria-hidden="true">👨‍🏫</span>
                Liste des Professeurs
            </h1>
            <p class="app-subtitle">Gérez les professeurs de l'établissement</p>
        </div>
    </header>

    <!-- Fil d'Ariane pour l'orientation -->
    <nav aria-label="Fil d'Ariane" class="breadcrumb">
        <div class="container">
            <ol class="breadcrumb-list">
                <li class="breadcrumb-item">
                    <a href="${pageContext.request.contextPath}/index.jsp">
                        <span aria-hidden="true">🏠</span> Accueil
                    </a>
                </li>
                <li class="breadcrumb-item active" aria-current="page">
                    Professeurs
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
                    <!-- Bouton Ajouter -->
                    <a href="${pageContext.request.contextPath}/prof?action=formulaireAjouter" 
                       class="btn btn-primary" 
                       aria-label="Ajouter un nouveau professeur">
                        <span aria-hidden="true">➕</span>
                        Ajouter un Professeur
                    </a>
                    
                    <!-- Recherche -->
                    <div class="search-box">
                        <label for="searchProf" class="search-label">
                            <span aria-hidden="true">🔍</span>
                            Rechercher :
                        </label>
                        <input 
                            type="text" 
                            id="searchProf" 
                            class="search-input"
                            placeholder="Rechercher par code ou nom..." 
                            oninput="filterTable('searchProf', '#profTable')"
                            aria-label="Rechercher un professeur par code ou nom"
                        >
                        <button class="btn-clear-search" 
                                onclick="clearSearch('searchProf', '#profTable')"
                                aria-label="Effacer la recherche"
                                title="Effacer la recherche">
                            ✕
                        </button>
                    </div>
                </div>
            </section>

            <!-- Compteur de résultats -->
            <div class="results-counter" aria-live="polite">
                <span id="resultCount">${profs.size()}</span> professeur(s) trouvé(s)
            </div>

            <!-- Tableau des professeurs -->
            <div class="table-container" role="region" aria-label="Liste des professeurs" tabindex="0">
                <table id="profTable" class="data-table">
                    <caption class="sr-only">Liste des professeurs avec leurs informations</caption>
                    <thead>
                        <tr>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(0)" aria-label="Trier par code">
                                    Code <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(1)" aria-label="Trier par nom">
                                    Nom <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(2)" aria-label="Trier par prénom">
                                    Prénom <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(3)" aria-label="Trier par grade">
                                    Grade <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty profs}">
                                <tr>
                                    <td colspan="5" class="empty-state">
                                        <div class="empty-message">
                                            <span aria-hidden="true" class="empty-icon">📭</span>
                                            <p>Aucun professeur trouvé</p>
                                            <a href="${pageContext.request.contextPath}/prof?action=formulaireAjouter" 
                                               class="btn btn-secondary">
                                                Ajouter le premier professeur
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="p" items="${profs}" varStatus="status">
                                    <tr class="table-row">
                                        <td>
                                            <span class="badge-code">${p.codeprof}</span>
                                        </td>
                                        <td>${p.nom}</td>
                                        <td>${p.prenom}</td>
                                        <td>
                                            <span class="grade-badge grade-${p.grade.toLowerCase()}">
                                                ${p.grade}
                                            </span>
                                        </td>
                                        <td class="actions-cell">
                                            <a href="${pageContext.request.contextPath}/prof?action=formulaireModifier&codeprof=${p.codeprof}"
                                               class="btn-action btn-edit"
                                               title="Modifier ${p.nom} ${p.prenom}"
                                               aria-label="Modifier le professeur ${p.nom} ${p.prenom}">
                                                <span aria-hidden="true">✏️</span>
                                                Modifier
                                            </a>
                                            <a href="${pageContext.request.contextPath}/prof?action=supprimer&codeprof=${p.codeprof}"
                                               class="btn-action btn-delete"
                                               title="Supprimer ${p.nom} ${p.prenom}"
                                               aria-label="Supprimer le professeur ${p.nom} ${p.prenom}"
                                               onclick="return confirmDelete('${p.nom} ${p.prenom}')">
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

            <!-- Pagination (optionnelle) -->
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
</body>
</html>