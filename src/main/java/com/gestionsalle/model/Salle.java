package com.gestionsalle.model;

import jakarta.persistence.*;
import java.util.Objects;

@Entity
@Table(name = "salle")
public class Salle {

    @Id
    @Column(name = "codesal", length = 20)
    private String codesal;

    @Column(name = "designation", length = 150, nullable = false)
    private String designation;

    public Salle() {}

    public Salle(String codesal, String designation) {
        this.codesal = codesal;
        this.designation = designation;
    }

    public String getCodesal() { return codesal; }
    public void setCodesal(String codesal) { this.codesal = codesal; }

    public String getDesignation() { return designation; }
    public void setDesignation(String designation) { this.designation = designation; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Salle)) return false;
        Salle salle = (Salle) o;
        return Objects.equals(codesal, salle.codesal);
    }

    @Override
    public int hashCode() {
        return Objects.hash(codesal);
    }
}