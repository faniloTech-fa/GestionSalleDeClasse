package com.gestionsalle.servlet;

import com.gestionsalle.dao.OccuperDAO;
import com.gestionsalle.dao.ProfDAO;
import com.gestionsalle.dao.SalleDAO;
import com.gestionsalle.model.Occuper;
import com.gestionsalle.model.OccuperId;
import com.gestionsalle.model.Prof;
import com.gestionsalle.model.Salle;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/occuper")
public class OccuperServlet extends HttpServlet {

    private OccuperDAO occuperDAO = new OccuperDAO();
    private ProfDAO profDAO = new ProfDAO();
    private SalleDAO salleDAO = new SalleDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        if (action == null) action = "liste";

        switch (action) {
            case "liste":
                List<Occuper> occupations = occuperDAO.listerTous();
                req.setAttribute("occupations", occupations);
                req.getRequestDispatcher("/views/occuper/liste.jsp")
                   .forward(req, resp);
                break;

            case "formulaireAjouter":
                req.setAttribute("profs", profDAO.listerTous());
                req.setAttribute("salles", salleDAO.listerTous());
                req.getRequestDispatcher("/views/occuper/formulaire.jsp")
                   .forward(req, resp);
                break;

            case "formulaireModifier":
                String cp = req.getParameter("codeprof");
                String cs = req.getParameter("codesal");
                String dt = req.getParameter("date");
                String hd = req.getParameter("heureDebut");
                String hf = req.getParameter("heureFin");
                if (cp != null && cs != null && dt != null && hd != null && hf != null) {
                    Occuper occ = occuperDAO.trouverParId(cp, cs, LocalDate.parse(dt), java.time.LocalTime.parse(hd), java.time.LocalTime.parse(hf));
                    req.setAttribute("occuper", occ);
                }
                req.setAttribute("profs", profDAO.listerTous());
                req.setAttribute("salles", salleDAO.listerTous());
                req.getRequestDispatcher("/views/occuper/formulaire.jsp").forward(req, resp);
                break;

            case "supprimer":
                String codeProfSup = req.getParameter("codeprof");
                String codeSalSup = req.getParameter("codesal");
                String dateSup = req.getParameter("date");
                String hdSup = req.getParameter("heureDebut");
                String hfSup = req.getParameter("heureFin");
                occuperDAO.supprimer(codeProfSup, codeSalSup, LocalDate.parse(dateSup), java.time.LocalTime.parse(hdSup), java.time.LocalTime.parse(hfSup));
                resp.sendRedirect(req.getContextPath() + "/occuper?action=liste");
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/occuper?action=liste");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        String codeprof = trimParameter(req.getParameter("codeprof"));
        String codesal = trimParameter(req.getParameter("codesal"));
        String date = trimParameter(req.getParameter("date"));
        String heureDebut = trimParameter(req.getParameter("heureDebut"));
        String heureFin = trimParameter(req.getParameter("heureFin"));

        if ("ajouter".equals(action)) {
            Prof prof = profDAO.trouverParCode(codeprof);
            Salle salle = salleDAO.trouverParCode(codesal);
            if (prof != null && salle != null && date != null && !date.isBlank() && heureDebut != null && heureFin != null) {
                LocalDate d = LocalDate.parse(date);
                java.time.LocalTime hd = java.time.LocalTime.parse(heureDebut);
                java.time.LocalTime hf = java.time.LocalTime.parse(heureFin);

                if (!hd.isBefore(hf)) {
                    req.setAttribute("error", "L'heure de début doit être antérieure à l'heure de fin.");
                } else {
                    List<Occuper> conflitsSalle = occuperDAO.trouverConflitsParSalleEtDate(codesal, d, hd, hf);
                    List<Occuper> conflitsProf = occuperDAO.trouverConflitsParProfEtDate(codeprof, d, hd, hf);
                    if (!conflitsSalle.isEmpty()) {
                        req.setAttribute("error", "Conflit d'occupation détecté pour la salle " + codesal + " à cet horaire.");
                        req.setAttribute("conflicts", conflitsSalle);
                    } else if (!conflitsProf.isEmpty()) {
                        req.setAttribute("error", "Le professeur " + prof.getNom() + " " + prof.getPrenom() + " a déjà une occupation à cet horaire.");
                        req.setAttribute("conflicts", conflitsProf);
                    } else {
                        Occuper occuper = new Occuper(prof, salle, d, hd, hf);
                        occuper.setLibere(false);
                        occuperDAO.ajouter(occuper);
                    }
                }
            } else {
                req.setAttribute("error", "Tous les champs sont requis.");
            }

            if (req.getAttribute("error") != null) {
                req.setAttribute("profs", profDAO.listerTous());
                req.setAttribute("salles", salleDAO.listerTous());
                req.getRequestDispatcher("/views/occuper/formulaire.jsp").forward(req, resp);
                return;
            }
        }

        if ("modifier".equals(action)) {
            String origCodeProf = req.getParameter("originalCodeProf");
            String origCodeSal = req.getParameter("originalCodeSal");
            String origDate = req.getParameter("originalDate");
            String origHd = req.getParameter("originalHeureDebut");
            String origHf = req.getParameter("originalHeureFin");

            Prof newProf = profDAO.trouverParCode(codeprof);
            Salle newSalle = salleDAO.trouverParCode(codesal);
            if (isFilled(origCodeProf) && isFilled(origCodeSal) && isFilled(origDate) && isFilled(origHd) && isFilled(origHf)
                    && newProf != null && newSalle != null && isFilled(date) && isFilled(heureDebut) && isFilled(heureFin)) {
                LocalDate d = LocalDate.parse(date);
                java.time.LocalTime hd = java.time.LocalTime.parse(heureDebut);
                java.time.LocalTime hf = java.time.LocalTime.parse(heureFin);
                Occuper existing = occuperDAO.trouverParId(origCodeProf, origCodeSal, LocalDate.parse(origDate), java.time.LocalTime.parse(origHd), java.time.LocalTime.parse(origHf));

                if (existing == null) {
                    req.setAttribute("error", "Occupation introuvable.");
                } else if (Boolean.TRUE.equals(existing.getLibere())) {
                    req.setAttribute("error", "Cette occupation est déjà libérée et ne peut plus être modifiée.");
                } else if (!hd.isBefore(hf)) {
                    req.setAttribute("error", "L'heure de début doit être antérieure à l'heure de fin.");
                } else {
                    OccuperId excludeId = new OccuperId(origCodeProf, origCodeSal, LocalDate.parse(origDate), java.time.LocalTime.parse(origHd), java.time.LocalTime.parse(origHf));
                    List<Occuper> conflitsSalle = occuperDAO.trouverConflitsParSalleEtDateExcl(codesal, d, hd, hf, excludeId);
                    List<Occuper> conflitsProf = occuperDAO.trouverConflitsParProfEtDateExcl(codeprof, d, hd, hf, excludeId);
                    if (!conflitsSalle.isEmpty()) {
                        req.setAttribute("error", "Conflit d'occupation détecté pour la salle " + codesal + " à cet horaire.");
                        req.setAttribute("conflicts", conflitsSalle);
                    } else if (!conflitsProf.isEmpty()) {
                        req.setAttribute("error", "Le professeur " + newProf.getNom() + " " + newProf.getPrenom() + " a déjà une occupation à cet horaire.");
                        req.setAttribute("conflicts", conflitsProf);
                    } else {
                        Occuper newOcc = new Occuper(newProf, newSalle, d, hd, hf);
                        newOcc.setLibere(parseBooleanParameter(req, "libere"));
                        occuperDAO.modifier(origCodeProf, origCodeSal, LocalDate.parse(origDate), java.time.LocalTime.parse(origHd), java.time.LocalTime.parse(origHf), newOcc);
                    }
                }
            } else {
                req.setAttribute("error", "Tous les champs sont requis.");
            }

            if (req.getAttribute("error") != null) {
                Occuper occToEdit = occuperDAO.trouverParId(origCodeProf, origCodeSal, LocalDate.parse(origDate), java.time.LocalTime.parse(origHd), java.time.LocalTime.parse(origHf));
                req.setAttribute("occuper", occToEdit);
                req.setAttribute("profs", profDAO.listerTous());
                req.setAttribute("salles", salleDAO.listerTous());
                req.getRequestDispatcher("/views/occuper/formulaire.jsp").forward(req, resp);
                return;
            }
        }

        if ("toggle".equals(action)) {
            String cpT = req.getParameter("codeprof");
            String csT = req.getParameter("codesal");
            String dtT = req.getParameter("date");
            String hdT = req.getParameter("heureDebut");
            String hfT = req.getParameter("heureFin");
            if (parseBooleanParameter(req, "libere")) {
                occuperDAO.setLibere(cpT, csT, LocalDate.parse(dtT), java.time.LocalTime.parse(hdT), java.time.LocalTime.parse(hfT), true);
            }
        }

        resp.sendRedirect(req.getContextPath() + "/occuper?action=liste");
    }

    private String trimParameter(String value) {
        return value == null ? null : value.trim();
    }

    private boolean isFilled(String value) {
        return value != null && !value.trim().isEmpty();
    }

    private boolean parseBooleanParameter(HttpServletRequest req, String name) {
        String[] values = req.getParameterValues(name);
        if (values == null || values.length == 0) {
            return false;
        }
        for (String value : values) {
            if ("true".equalsIgnoreCase(value) || "on".equalsIgnoreCase(value)) {
                return true;
            }
        }
        return false;
    }
}
