<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Application de gestion des salles de classe - Interface simple et accessible">
    <title>Gestion des Salles - Accueil</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/accessibility.css">
</head>
<body>
    <!-- Message d'aide pour navigation clavier -->
    <a href="#main-content" class="skip-link">Aller au contenu principal</a>
    
    <!-- En-tête principal -->
    <header role="banner" class="main-header">
        <div class="container">
            <h1 class="app-title">
                <span class="icon" aria-hidden="true">🏫</span>
                Gestion des Salles de Classe
            </h1>
            <p class="app-subtitle">Application de gestion simple et efficace</p>
        </div>
    </header>

    <!-- Barre de navigation accessible -->
    <nav role="navigation" aria-label="Navigation principale" class="main-nav">
        <div class="container">
            <ul class="nav-list">
                <li class="nav-item">
                    <a href="prof" class="nav-link" aria-current="page">
                        <span class="nav-icon" aria-hidden="true">👨‍🏫</span>
                        <span class="nav-text">Gestion des Professeurs</span>
                        <span class="nav-description">Ajouter, modifier ou supprimer des professeurs</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="salle" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">🏢</span>
                        <span class="nav-text">Gestion des Salles</span>
                        <span class="nav-description">Gérer les salles de classe disponibles</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="occuper" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">📅</span>
                        <span class="nav-text">Gestion des Occupations</span>
                        <span class="nav-description">Planifier l'occupation des salles</span>
                    </a>
                </li>
            </ul>
        </div>
    </nav>

    <!-- Contenu principal -->
    <main id="main-content" role="main" class="main-content">
        <div class="container">
            <section aria-labelledby="welcome-heading" class="welcome-section">
                <h2 id="welcome-heading" class="section-title">Bienvenue dans l'application</h2>
                <p class="welcome-text">
                    Cette application vous permet de gérer facilement les salles de classe, 
                    les professeurs et leurs occupations. Utilisez les cartes ci-dessous 
                    pour accéder aux différentes sections.
                </p>
            </section>
            <div>
                <h2>c'est une informations de teste</h2>
            </div>

            <!-- Cartes d'accès rapide -->
            <section aria-label="Accès rapide" class="quick-access">
                <div class="cards-grid">
                    <!-- Carte Professeurs -->
                    <article class="card">
                        <h3 class="card-title">Professeurs</h3>
                        <p class="card-description">
                            Gérez la liste des professeurs et leurs informations.
                        </p>
                        <a href="prof" class="card-link">
                            Accéder aux professeurs
                            <span aria-hidden="true">→</span>
                        </a>
                    </article>

                    <!-- Carte Salles -->
                    <article class="card">
                        <h3 class="card-title">Salles</h3>
                        <p class="card-description">
                            Consultez et modifiez les salles de classe disponibles.
                        </p>
                        <a href="salle" class="card-link">
                            Accéder aux salles
                            <span aria-hidden="true">→</span>
                        </a>
                    </article>

                    <!-- Carte Occupations -->
                    <article class="card">
                        <h3 class="card-title">Occupations</h3>
                        <p class="card-description">
                            Planifiez les occupations des salles par les professeurs.
                        </p>
                        <a href="occuper" class="card-link">
                            Accéder aux occupations
                            <span aria-hidden="true">→</span>
                        </a>
                    </article>
                </div>
            </section>

            <!-- Informations techniques -->
            <footer class="tech-info" role="contentinfo">
                <p class="tech-stack">
                    <span class="badge">JSP</span>
                    <span class="badge">Hibernate</span>
                    <span class="badge">PostgreSQL</span>
                </p>
            </footer>
        </div>
    </main>

    <!-- Pied de page -->
    <footer role="contentinfo" class="main-footer">
        <div class="container">
            <p>&copy; 2026 - Application de Gestion des Salles de Classe</p>
            <button class="accessibility-btn" onclick="toggleAccessibility()" aria-label="Options d'accessibilité">
                ♿ Accessibilité
            </button>
        </div>
    </footer>

    <!-- Chargement des scripts -->
    <script src="js/main.js" defer></script>
</body>
</html>