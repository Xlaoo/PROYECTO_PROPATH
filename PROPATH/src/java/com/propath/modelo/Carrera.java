package com.propath.modelo;

import java.io.Serializable;

public class Carrera implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String nombre;
    private String area;
    private String estado;

    public Carrera() {
    }

    public Carrera(int id, String nombre, String area, String estado) {
        this.id = id;
        this.nombre = nombre;
        this.area = area;
        this.estado = estado;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getArea() {
        return area;
    }

    public void setArea(String area) {
        this.area = area;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }
}
