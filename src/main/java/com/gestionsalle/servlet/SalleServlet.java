package com.gestionsalle.servlet;

import com.gestionsalle.dao.SalleDAO;
import com.gestionsalle.model.Salle;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/salle")
public class SalleServlet extends HttpServlet {

    private SalleDAO salleDAO = new SalleDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        if (action == null) action = "liste";

        switch (action) {
            case "liste":
                List<Salle> salles = salleDAO.listerTous();
                req.setAttribute("salles", salles);
                req.getRequestDispatcher("/views/salle/liste.jsp")
                   .forward(req, resp);
                break;

            case "formulaireAjouter":
                req.getRequestDispatcher("/views/salle/formulaire.jsp")
                   .forward(req, resp);
                break;

            case "formulaireModifier":
                String codesal = req.getParameter("codesal");
                Salle salle = salleDAO.trouverParCode(codesal);
                req.setAttribute("salle", salle);
                req.getRequestDispatcher("/views/salle/formulaire.jsp")
                   .forward(req, resp);
                break;

            case "supprimer":
                String codeSupp = req.getParameter("codesal");
                salleDAO.supprimer(codeSupp);
                resp.sendRedirect(req.getContextPath() + "/salle?action=liste");
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/salle?action=liste");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        String codesal = req.getParameter("codesal");
        String designation = req.getParameter("designation");

        String originalCode = req.getParameter("originalCode");
        Salle salle = new Salle(codesal, designation);

        if ("ajouter".equals(action)) {
            salleDAO.ajouter(salle);
        } else if ("modifier".equals(action)) {
            String newCodeNumeric = codesal != null ? codesal.trim() : "";
            String newFullCode = newCodeNumeric.matches("\\d+") ? String.format("SALL-%03d", Integer.parseInt(newCodeNumeric)) : newCodeNumeric;

            if (originalCode == null) originalCode = salle.getCodesal();

            if (!newFullCode.equals(originalCode)) {
                if (salleDAO.existsByCode(newFullCode)) {
                    req.setAttribute("error", "Le code " + newFullCode + " existe déjà.");
                    Salle existing = salleDAO.trouverParCode(originalCode);
                    req.setAttribute("salle", existing);
                    req.getRequestDispatcher("/views/salle/formulaire.jsp").forward(req, resp);
                    return;
                }
                salleDAO.changeCode(originalCode, newFullCode);
            }

            Salle toUpdate = salleDAO.trouverParCode(newFullCode);
            if (toUpdate != null) {
                toUpdate.setDesignation(designation);
                salleDAO.modifier(toUpdate);
            }
        }

        resp.sendRedirect(req.getContextPath() + "/salle?action=liste");
    }
}
