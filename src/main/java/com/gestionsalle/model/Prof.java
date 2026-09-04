package com.gestionsalle.model;

import jakarta.persistence.*;
import java.util.Objects;

@Entity
@Table(name = "prof")
public class Prof {

    @Id
    @Column(name = "codeprof", length = 20)
    private String codeprof;

    @Column(name = "nom", length = 100, nullable = false)
    private String nom;

    @Column(name = "prenom", length = 100)
    private String prenom;

    @Column(name = "grade", length = 50)
    private String grade;

    public Prof() {}

    public Prof(String codeprof, String nom, String prenom, String grade) {
        this.codeprof = codeprof;
        this.nom = nom;
        this.prenom = prenom;
        this.grade = grade;
    }

    public String getCodeprof() { return codeprof; }
    public void setCodeprof(String codeprof) { this.codeprof = codeprof; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }

    public String getGrade() { return grade; }
    public void setGrade(String grade) { this.grade = grade; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Prof)) return false;
        Prof prof = (Prof) o;
        return Objects.equals(codeprof, prof.codeprof);
    }

    @Override
    public int hashCode() {
        return Objects.hash(codeprof);
    }
}