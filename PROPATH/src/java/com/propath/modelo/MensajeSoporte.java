package com.propath.modelo;

import java.io.Serializable;

public class MensajeSoporte implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int idConversacion;
    private String remitenteTipo; // EMPRESA, ADMIN
    private int remitenteId;
    private String nombreRemitente;
    private String mensaje;
    private boolean leido;
    private String fechaEnvio;

    public MensajeSoporte() {
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getIdConversacion() {
        return idConversacion;
    }

    public void setIdConversacion(int idConversacion) {
        this.idConversacion = idConversacion;
    }

    public String getRemitenteTipo() {
        return remitenteTipo;
    }

    public void setRemitenteTipo(String remitenteTipo) {
        this.remitenteTipo = remitenteTipo;
    }

    public int getRemitenteId() {
        return remitenteId;
    }

    public void setRemitenteId(int remitenteId) {
        this.remitenteId = remitenteId;
    }

    public String getNombreRemitente() {
        return nombreRemitente;
    }

    public void setNombreRemitente(String nombreRemitente) {
        this.nombreRemitente = nombreRemitente;
    }

    public String getMensaje() {
        return mensaje;
    }

    public void setMensaje(String mensaje) {
        this.mensaje = mensaje;
    }

    public boolean isLeido() {
        return leido;
    }

    public void setLeido(boolean leido) {
        this.leido = leido;
    }

    public String getFechaEnvio() {
        return fechaEnvio;
    }

    public void setFechaEnvio(String fechaEnvio) {
        this.fechaEnvio = fechaEnvio;
    }
}
