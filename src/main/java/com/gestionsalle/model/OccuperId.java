package com.gestionsalle.model;

import jakarta.persistence.Embeddable;
import java.io.Serializable;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Objects;

@Embeddable
public class OccuperId implements Serializable {

    private String codeprof;
    private String codesal;
    private LocalDate date;
    private LocalTime heureDebut;
    private LocalTime heureFin;

    public OccuperId() {}

    public OccuperId(String codeprof, String codesal, LocalDate date, LocalTime heureDebut, LocalTime heureFin) {
        this.codeprof = codeprof;
        this.codesal = codesal;
        this.date = date;
        this.heureDebut = heureDebut;
        this.heureFin = heureFin;
    }

    public String getCodeprof() { return codeprof; }
    public void setCodeprof(String codeprof) { this.codeprof = codeprof; }

    public String getCodesal() { return codesal; }
    public void setCodesal(String codesal) { this.codesal = codesal; }

    public LocalDate getDate() { return date; }
    public void setDate(LocalDate date) { this.date = date; }

    public LocalTime getHeureDebut() { return heureDebut; }
    public void setHeureDebut(LocalTime heureDebut) { this.heureDebut = heureDebut; }

    public LocalTime getHeureFin() { return heureFin; }
    public void setHeureFin(LocalTime heureFin) { this.heureFin = heureFin; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof OccuperId)) return false;
        OccuperId that = (OccuperId) o;
        return Objects.equals(codeprof, that.codeprof) &&
               Objects.equals(codesal, that.codesal) &&
               Objects.equals(date, that.date);
    }

    @Override
    public int hashCode() {
        return Objects.hash(codeprof, codesal, date, heureDebut, heureFin);
    }
}