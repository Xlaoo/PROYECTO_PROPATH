package com.propath.modelo;

import java.io.Serializable;

public class Universidad implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String nombre;
    private String siglas;
    private String tipo;
    private String estado;

    public Universidad() {
    }

    public Universidad(int id, String nombre, String siglas, String tipo, String estado) {
        this.id = id;
        this.nombre = nombre;
        this.siglas = siglas;
        this.tipo = tipo;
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

    public String getSiglas() {
        return siglas;
    }

    public void setSiglas(String siglas) {
        this.siglas = siglas;
    }

    public String getTipo() {
        return tipo;
    }

    public void setTipo(String tipo) {
        this.tipo = tipo;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }
}
