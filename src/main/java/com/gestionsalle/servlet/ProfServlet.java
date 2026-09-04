package com.gestionsalle.servlet;

import com.gestionsalle.dao.ProfDAO;
import com.gestionsalle.model.Prof;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/prof")
public class ProfServlet extends HttpServlet {

    private ProfDAO profDAO = new ProfDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        if (action == null) action = "liste";

        switch (action) {

            case "liste":
                List<Prof> profs = profDAO.listerTous();
                req.setAttribute("profs", profs);
                req.getRequestDispatcher("/views/prof/liste.jsp")
                   .forward(req, resp);
                break;

            case "formulaireAjouter":
                req.getRequestDispatcher("/views/prof/formulaire.jsp")
                   .forward(req, resp);
                break;

            case "formulaireModifier":
                String code = req.getParameter("codeprof");
                Prof prof = (code != null && !code.isEmpty()) ? profDAO.trouverParCode(code) : null;
                req.setAttribute("prof", prof);
                req.getRequestDispatcher("/views/prof/formulaire.jsp")
                   .forward(req, resp);
                break;

            case "supprimer":
                String codeSupp = req.getParameter("codeprof");
                profDAO.supprimer(codeSupp);
                resp.sendRedirect(req.getContextPath() + "/prof?action=liste");
                break;

            case "rechercher":
                String recherche = req.getParameter("recherche");
                String typeRecherche = req.getParameter("type");
                List<Prof> resultats;

                if ("code".equals(typeRecherche)) {
                    String rechercheCode = (recherche != null && !recherche.isEmpty()) ? recherche : null;
                    Prof trouve = (rechercheCode != null) ? profDAO.trouverParCode(rechercheCode) : null;
                    resultats = (trouve != null)
                        ? List.of(trouve)
                        : List.of();
                } else {
                    resultats = profDAO.rechercherParNom(recherche);
                }

                req.setAttribute("profs", resultats);
                req.setAttribute("recherche", recherche);
                req.getRequestDispatcher("/views/prof/liste.jsp")
                   .forward(req, resp);
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/prof?action=liste");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        String codeprof = req.getParameter("codeprof");
        String nom      = req.getParameter("nom");
        String prenom   = req.getParameter("prenom");
        String grade    = req.getParameter("grade");
        String gradeOther = req.getParameter("gradeOther");

        // If user selected 'Autre', prefer the explicit text field when provided
        if ((grade == null || grade.isEmpty() || "Autre".equals(grade)) && gradeOther != null && !gradeOther.trim().isEmpty()) {
            grade = gradeOther.trim();
        }

        String originalCode = req.getParameter("originalCode"); // full code like PROF-001

        Prof profObj = new Prof(codeprof, nom, prenom, grade);

        if ("ajouter".equals(action)) {
            profDAO.ajouter(profObj);
        } else if ("modifier".equals(action)) {
            // codeprof here may be numeric only (e.g., "002") or full; normalize
            String newCodeNumeric = codeprof != null ? codeprof.trim() : "";
            String newFullCode = newCodeNumeric.matches("\\d+") ? String.format("PROF-%03d", Integer.parseInt(newCodeNumeric)) : newCodeNumeric;

            if (originalCode == null) originalCode = profObj.getCodeprof();

            if (!newFullCode.equals(originalCode)) {
                // check uniqueness
                if (profDAO.existsByCode(newFullCode)) {
                    req.setAttribute("error", "Le code " + newFullCode + " existe déjà.");
                    Prof existing = profDAO.trouverParCode(originalCode);
                    req.setAttribute("prof", existing);
                    req.getRequestDispatcher("/views/prof/formulaire.jsp").forward(req, resp);
                    return;
                }
                // change PK in DB (ON UPDATE CASCADE will update occuper)
                profDAO.changeCode(originalCode, newFullCode);
            }

            // update remaining fields
            Prof toUpdate = profDAO.trouverParCode(newFullCode);
            if (toUpdate != null) {
                toUpdate.setNom(nom);
                toUpdate.setPrenom(prenom);
                toUpdate.setGrade(grade);
                profDAO.modifier(toUpdate);
            }
        }

        resp.sendRedirect(req.getContextPath() + "/prof?action=liste");
    }
}