package com.gestionsalle.dao;

import com.gestionsalle.model.Occuper;
import com.gestionsalle.model.OccuperId;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public class OccuperDAO {

    public void ajouter(Occuper occuper) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            // Ensure prof and salle are managed entities to avoid accidental inserts
            if (occuper.getProf() != null) {
                String cp = occuper.getProf().getCodeprof();
                com.gestionsalle.model.Prof managedProf = session.get(com.gestionsalle.model.Prof.class, cp);
                occuper.setProf(managedProf);
            }
            if (occuper.getSalle() != null) {
                String cs = occuper.getSalle().getCodesal();
                com.gestionsalle.model.Salle managedSalle = session.get(com.gestionsalle.model.Salle.class, cs);
                occuper.setSalle(managedSalle);
            }
            // Rebuild embedded id from managed entities
            if (occuper.getProf() != null && occuper.getSalle() != null && occuper.getId() != null) {
                occuper.getId().setCodeprof(occuper.getProf().getCodeprof());
                occuper.getId().setCodesal(occuper.getSalle().getCodesal());
            }
            session.persist(occuper);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    public List<Occuper> listerTous() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("FROM Occuper", Occuper.class).list();
        }
    }

    public List<Occuper> trouverConflitsParSalleEtDate(String codesal, LocalDate date, LocalTime debut, LocalTime fin) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                "FROM Occuper o WHERE o.id.codesal = :cs AND o.id.date = :d AND NOT (o.id.heureFin <= :debut OR o.id.heureDebut >= :fin)",
                Occuper.class)
                .setParameter("cs", codesal)
                .setParameter("d", date)
                .setParameter("debut", debut)
                .setParameter("fin", fin)
                .list();
        }
    }

    public List<Occuper> trouverConflitsParSalleEtDateExcl(String codesal, LocalDate date, LocalTime debut, LocalTime fin, OccuperId exclude) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<Occuper> query = session.createQuery(
                "FROM Occuper o WHERE o.id.codesal = :cs AND o.id.date = :d AND NOT (o.id.heureFin <= :debut OR o.id.heureDebut >= :fin)"
                + (exclude != null ? " AND NOT (o.id.codeprof = :origCodeprof AND o.id.codesal = :origCodesal AND o.id.date = :origDate AND o.id.heureDebut = :origHeureDebut AND o.id.heureFin = :origHeureFin)" : ""),
                Occuper.class);
            query.setParameter("cs", codesal)
                .setParameter("d", date)
                .setParameter("debut", debut)
                .setParameter("fin", fin);
            if (exclude != null) {
                query.setParameter("origCodeprof", exclude.getCodeprof())
                    .setParameter("origCodesal", exclude.getCodesal())
                    .setParameter("origDate", exclude.getDate())
                    .setParameter("origHeureDebut", exclude.getHeureDebut())
                    .setParameter("origHeureFin", exclude.getHeureFin());
            }
            return query.list();
        }
    }

    public List<Occuper> trouverConflitsParProfEtDate(String codeprof, LocalDate date, LocalTime debut, LocalTime fin) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                "FROM Occuper o WHERE o.id.codeprof = :cp AND o.id.date = :d AND NOT (o.id.heureFin <= :debut OR o.id.heureDebut >= :fin)",
                Occuper.class)
                .setParameter("cp", codeprof)
                .setParameter("d", date)
                .setParameter("debut", debut)
                .setParameter("fin", fin)
                .list();
        }
    }

    public List<Occuper> trouverConflitsParProfEtDateExcl(String codeprof, LocalDate date, LocalTime debut, LocalTime fin, OccuperId exclude) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<Occuper> query = session.createQuery(
                "FROM Occuper o WHERE o.id.codeprof = :cp AND o.id.date = :d AND NOT (o.id.heureFin <= :debut OR o.id.heureDebut >= :fin)"
                + (exclude != null ? " AND NOT (o.id.codeprof = :origCodeprof AND o.id.codesal = :origCodesal AND o.id.date = :origDate AND o.id.heureDebut = :origHeureDebut AND o.id.heureFin = :origHeureFin)" : ""),
                Occuper.class);
            query.setParameter("cp", codeprof)
                .setParameter("d", date)
                .setParameter("debut", debut)
                .setParameter("fin", fin);
            if (exclude != null) {
                query.setParameter("origCodeprof", exclude.getCodeprof())
                    .setParameter("origCodesal", exclude.getCodesal())
                    .setParameter("origDate", exclude.getDate())
                    .setParameter("origHeureDebut", exclude.getHeureDebut())
                    .setParameter("origHeureFin", exclude.getHeureFin());
            }
            return query.list();
        }
    }

    public Occuper trouverParId(String codeprof, String codesal, LocalDate date, LocalTime heureDebut, LocalTime heureFin) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(Occuper.class, new OccuperId(codeprof, codesal, date, heureDebut, heureFin));
        }
    }

    public void supprimer(String codeprof, String codesal, LocalDate date, LocalTime heureDebut, LocalTime heureFin) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Occuper occuper = session.get(Occuper.class, new OccuperId(codeprof, codesal, date, heureDebut, heureFin));
            if (occuper != null) {
                session.remove(occuper);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    public void modifier(String origCodeProf, String origCodesal, LocalDate origDate, LocalTime origHeureDebut, LocalTime origHeureFin, Occuper newOccuper) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Occuper existing = session.get(Occuper.class, new OccuperId(origCodeProf, origCodesal, origDate, origHeureDebut, origHeureFin));
            if (existing != null) {
                session.remove(existing);
            }

            // attach managed prof/salle for newOccuper
            if (newOccuper.getProf() != null) {
                String cp = newOccuper.getProf().getCodeprof();
                com.gestionsalle.model.Prof managedProf = session.get(com.gestionsalle.model.Prof.class, cp);
                newOccuper.setProf(managedProf);
            }
            if (newOccuper.getSalle() != null) {
                String cs = newOccuper.getSalle().getCodesal();
                com.gestionsalle.model.Salle managedSalle = session.get(com.gestionsalle.model.Salle.class, cs);
                newOccuper.setSalle(managedSalle);
            }

            // ensure id matches managed entities
            if (newOccuper.getProf() != null && newOccuper.getSalle() != null && newOccuper.getId() != null) {
                newOccuper.getId().setCodeprof(newOccuper.getProf().getCodeprof());
                newOccuper.getId().setCodesal(newOccuper.getSalle().getCodesal());
            }

            session.persist(newOccuper);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    public void setLibere(String codeprof, String codesal, LocalDate date, LocalTime heureDebut, LocalTime heureFin, boolean libere) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Occuper occ = session.get(Occuper.class, new OccuperId(codeprof, codesal, date, heureDebut, heureFin));
            if (occ != null) {
                if (Boolean.FALSE.equals(occ.getLibere()) && libere) {
                    occ.setLibere(true);
                }
                session.merge(occ);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }
}
