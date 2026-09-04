package com.gestionsalle.dao;

import com.gestionsalle.model.Salle;
import org.hibernate.Session;
import org.hibernate.Transaction;
import java.util.List;

public class SalleDAO {

    public void ajouter(Salle salle) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            if (salle.getCodesal() == null || salle.getCodesal().isEmpty()) {
                salle.setCodesal(nextCode());
            }
            session.persist(salle);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    // Generate next codesal like SALL-001
    public String nextCode() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String sql = "SELECT codesal FROM salle WHERE codesal LIKE 'SALL-%' ORDER BY codesal DESC LIMIT 1";
            Object res = session.createNativeQuery(sql).uniqueResult();
            if (res == null) return "SALL-001";
            String last = res.toString();
            String[] parts = last.split("-");
            int n = 0;
            try { n = Integer.parseInt(parts[1]); } catch (Exception ex) { n = 0; }
            return String.format("SALL-%03d", n + 1);
        }
    }

    public List<Salle> listerTous() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("FROM Salle", Salle.class).list();
        }
    }

    public Salle trouverParCode(String codesal) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(Salle.class, codesal);
        }
    }

    public void modifier(Salle salle) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.merge(salle);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    public void supprimer(String codesal) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Salle salle = session.get(Salle.class, codesal);
            if (salle != null) {
                session.remove(salle);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    public boolean existsByCode(String codesal) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Object res = session.createQuery("SELECT 1 FROM Salle WHERE codesal = :c")
                    .setParameter("c", codesal)
                    .uniqueResult();
            return res != null;
        }
    }

    public void changeCode(String oldCode, String newCode) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.createNativeQuery("UPDATE salle SET codesal = :new WHERE codesal = :old")
                    .setParameter("new", newCode)
                    .setParameter("old", oldCode)
                    .executeUpdate();
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }
}
