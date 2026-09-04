package com.gestionsalle.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalTime;

@Entity
@Table(name = "occuper")
public class Occuper {

    @EmbeddedId
    private OccuperId id;

    @Column(name = "libere")
    private Boolean libere = false;

    // transient computed flag used by UI to show current status
    @Transient
    private boolean libereNow = false;

    @ManyToOne
    @MapsId("codeprof")
    @JoinColumn(name = "codeprof")
    private Prof prof;

    @ManyToOne
    @MapsId("codesal")
    @JoinColumn(name = "codesal")
    private Salle salle;

    // Constructeur vide
    public Occuper() {}

    // Constructeur complet
    public Occuper(Prof prof, Salle salle, LocalDate date, LocalTime heureDebut, LocalTime heureFin) {
        this.prof = prof;
        this.salle = salle;
        String cp = (prof != null) ? prof.getCodeprof() : null;
        String cs = (salle != null) ? salle.getCodesal() : null;
        this.id = new OccuperId(cp, cs, date, heureDebut, heureFin);
    }

    // Getters et Setters
    public OccuperId getId() { return id; }
    public void setId(OccuperId id) { this.id = id; }

    public Prof getProf() { return prof; }
    public void setProf(Prof prof) { this.prof = prof; }

    public Salle getSalle() { return salle; }
    public void setSalle(Salle salle) { this.salle = salle; }

    public LocalDate getDate() { return id.getDate(); }
    public LocalTime getHeureDebut() { return id.getHeureDebut(); }
    public LocalTime getHeureFin() { return id.getHeureFin(); }
    
    public Boolean getLibere() { return libere; }
    public void setLibere(Boolean libere) { this.libere = libere; }

    public boolean isLibereNow() { return libereNow; }
    public void setLibereNow(boolean libereNow) { this.libereNow = libereNow; }
}