<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Liste des occupations des salles de classe">
    <title>Liste des Occupations - Gestion Salles</title>
    
    <!-- Styles CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/accessibility.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/table.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/occupation.css">
</head>
<body>
    <!-- Lien d'évitement -->
    <a href="#main-content" class="skip-link">Aller au contenu principal</a>
    
    <!-- En-tête -->
    <header role="banner" class="main-header">
        <div class="container">
            <h1 class="app-title">
                <span class="icon" aria-hidden="true">📅</span>
                Liste des Occupations
            </h1>
            <p class="app-subtitle">Planifiez et gérez l'occupation des salles de classe</p>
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
                    Occupations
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
                    <a href="${pageContext.request.contextPath}/occuper?action=formulaireAjouter" 
                       class="btn btn-primary" 
                       aria-label="Ajouter une nouvelle occupation">
                        <span aria-hidden="true">➕</span>
                        Ajouter une Occupation
                    </a>
                    
                    <div class="search-box">
                        <label for="searchOcc" class="search-label">
                            <span aria-hidden="true">🔍</span>
                            Rechercher :
                        </label>
                        <input 
                            type="text" 
                            id="searchOcc" 
                            class="search-input"
                            placeholder="Rechercher par prof, salle ou date..." 
                            oninput="filterTableOccupation('searchOcc', '#occTable')"
                            aria-label="Rechercher une occupation par professeur, salle ou date"
                        >
                        <button type="button" class="btn-clear-search" 
                            onclick="refreshOccupationPage()"
                                aria-label="Effacer la recherche"
                                title="Effacer la recherche">
                            ✕
                        </button>
                    </div>

                    <div class="date-range-search" role="group" aria-label="Rechercher par période">
                        <span class="search-label"><span aria-hidden="true">📅</span> Période :</span>
                        <label for="dateFrom" class="sr-only">Date de début</label>
                        <input
                            type="date"
                            id="dateFrom"
                            class="date-filter-input"
                            aria-label="Date de début"
                            oninput="filterTableOccupation('searchOcc', '#occTable')"
                            onchange="filterTableOccupation('searchOcc', '#occTable')"
                        >
                        <span aria-hidden="true">→</span>
                        <label for="dateTo" class="sr-only">Date de fin</label>
                        <input
                            type="date"
                            id="dateTo"
                            class="date-filter-input"
                            aria-label="Date de fin"
                            oninput="filterTableOccupation('searchOcc', '#occTable')"
                            onchange="filterTableOccupation('searchOcc', '#occTable')"
                        >
                        <button type="button" class="date-preset" onclick="setDateRange('week')">Cette semaine</button>
                        <button type="button" class="date-preset" onclick="setDateRange('month')">Ce mois</button>
                        <button type="button" class="btn-clear-date" onclick="refreshOccupationPage()" aria-label="Réinitialiser la recherche par période" title="Réinitialiser la recherche par période">✕</button>
                        <output id="date-range-status" class="date-range-status" aria-live="polite"></output>
                    </div>
                    
                    <!-- Filtres rapides -->
                    <div class="filter-chips">
                        <button class="filter-chip active" onclick="filterByStatus('all')" aria-pressed="true">
                            Tous
                        </button>
                        <button class="filter-chip" onclick="filterByStatus('occupe')" aria-pressed="false">
                            🟢 Occupées
                        </button>
                        <button class="filter-chip" onclick="filterByStatus('libre')" aria-pressed="false">
                            🔴 Libérées
                        </button>
                    </div>
                </div>
            </section>

            <!-- Compteur et statistiques -->
            <div class="stats-bar">
                <div class="results-counter" aria-live="polite">
                    <span id="resultCount">${occupations.size()}</span> occupation(s) trouvée(s)
                </div>
                <div class="stats-summary">
                    <span class="stat-item stat-occupe">
                        🟢 <span id="countOccupe">0</span> occupée(s)
                    </span>
                    <span class="stat-item stat-libre">
                        🔴 <span id="countLibre">0</span> libérée(s)
                    </span>
                </div>
            </div>

            <!-- Tableau des occupations -->
            <div class="table-container" role="region" aria-label="Liste des occupations" tabindex="0">
                <table id="occTable" class="data-table">
                    <caption class="sr-only">Liste des occupations avec leurs détails</caption>
                    <thead>
                        <tr>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(0)" aria-label="Trier par professeur">
                                    Professeur <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(1)" aria-label="Trier par salle">
                                    Salle <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">
                                <button class="sort-btn" onclick="sortTable(2)" aria-label="Trier par date">
                                    Date <span aria-hidden="true">↕</span>
                                </button>
                            </th>
                            <th scope="col">Horaires</th>
                            <th scope="col">Statut</th>
                            <th scope="col">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty occupations}">
                                <tr>
                                    <td colspan="6" class="empty-state">
                                        <div class="empty-message">
                                            <span aria-hidden="true" class="empty-icon">📭</span>
                                            <p>Aucune occupation trouvée</p>
                                            <a href="${pageContext.request.contextPath}/occuper?action=formulaireAjouter" 
                                               class="btn btn-secondary">
                                                Planifier la première occupation
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="o" items="${occupations}">
                                    <tr class="table-row ${o.libere ? 'row-libere' : 'row-occupe'}" 
                                        data-status="${o.libere ? 'libre' : 'occupe'}"
                                        data-date="${o.id.date}"
                                        data-date-fr="${o.id.date.dayOfMonth}/${o.id.date.monthValue}/${o.id.date.year}">
                                        
                                        <!-- Professeur -->
                                        <td>
                                            <div class="prof-info">
                                                <span class="prof-avatar" aria-hidden="true">👨‍🏫</span>
                                                <div>
                                                    <strong>${o.prof.nom} ${o.prof.prenom}</strong>
                                                    <small class="prof-grade">${o.prof.grade}</small>
                                                </div>
                                            </div>
                                        </td>
                                        
                                        <!-- Salle -->
                                        <td>
                                            <div class="salle-info">
                                                <span class="badge-code">${o.salle.codesal}</span>
                                                <span class="salle-designation">${o.salle.designation}</span>
                                            </div>
                                        </td>
                                        
                                        <!-- Date -->
                                        <td>
                                            <span class="date-badge">
                                                📆 ${o.id.date}
                                                <span class="date-weekday" data-date="${o.id.date}"></span>
                                            </span>
                                        </td>
                                        
                                        <!-- Horaires -->
                                        <td>
                                            <div class="time-range">
                                                <span class="time-start">🕐 ${o.id.heureDebut}</span>
                                                <span class="time-separator">→</span>
                                                <span class="time-end">🕑 ${o.id.heureFin}</span>
                                            </div>
                                        </td>
                                        
                                        <!-- Statut -->
                                        <td>
                                            <c:choose>
                                                <c:when test="${o.libere}">
                                                    <span class="status-badge status-libre">
                                                        🔴 Libérée
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-badge status-occupe">
                                                        🟢 Occupée
                                                    </span>
                                                    
                                                    <!-- Toggle libération -->
                                                    <form id="toggleForm_${o.prof.codeprof}_${o.salle.codesal}_${o.id.date}_${o.id.heureDebut}_${o.id.heureFin}" 
                                                          action="${pageContext.request.contextPath}/occuper" 
                                                          method="post" 
                                                          class="toggle-form">
                                                        <input type="hidden" name="action" value="toggle" />
                                                        <input type="hidden" name="codeprof" value="${o.prof.codeprof}" />
                                                        <input type="hidden" name="codesal" value="${o.salle.codesal}" />
                                                        <input type="hidden" name="date" value="${o.id.date}" />
                                                        <input type="hidden" name="heureDebut" value="${o.id.heureDebut}" />
                                                        <input type="hidden" name="heureFin" value="${o.id.heureFin}" />
                                                        <input type="hidden" name="libere" value="true" />
                                                        <button type="button" 
                                                                class="btn-liberer"
                                                                onclick="confirmLiberation(this)"
                                                                aria-label="Libérer cette occupation">
                                                            🔓 Libérer
                                                        </button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        
                                        <!-- Actions -->
                                        <td class="actions-cell">
                                            <a href="${pageContext.request.contextPath}/occuper?action=formulaireModifier&codeprof=${o.prof.codeprof}&codesal=${o.salle.codesal}&date=${o.id.date}&heureDebut=${o.id.heureDebut}&heureFin=${o.id.heureFin}"
                                               class="btn-action btn-edit"
                                               title="Modifier l'occupation"
                                               aria-label="Modifier l'occupation du ${o.id.date}">
                                                <span aria-hidden="true">✏️</span>
                                                Modifier
                                            </a>
                                            <a href="${pageContext.request.contextPath}/occuper?action=supprimer&codeprof=${o.prof.codeprof}&codesal=${o.salle.codesal}&date=${o.id.date}&heureDebut=${o.id.heureDebut}&heureFin=${o.id.heureFin}"
                                               class="btn-action btn-delete"
                                               title="Supprimer l'occupation"
                                               aria-label="Supprimer l'occupation du ${o.id.date}"
                                               onclick="return confirmDeleteOccupation('${o.prof.nom} ${o.prof.prenom}', '${o.id.date}')">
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
    <script src="${pageContext.request.contextPath}/js/occupation.js" defer></script>
</body>
</html>