package com.propath.modelo;

import java.io.Serializable;

public class MensajeChatPostulacion implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int idPostulacion;
    private String remitenteTipo; // EMPRESA, ESTUDIANTE
    private int remitenteId;
    private String remitenteNombre;
    private String remitenteFoto;
    private String mensaje;
    private boolean leido;
    private String fechaEnvio;

    public MensajeChatPostulacion() {
    }

    public MensajeChatPostulacion(int id, int idPostulacion, String remitenteTipo, int remitenteId, String mensaje, boolean leido, String fechaEnvio) {
        this.id = id;
        this.idPostulacion = idPostulacion;
        this.remitenteTipo = remitenteTipo;
        this.remitenteId = remitenteId;
        this.mensaje = mensaje;
        this.leido = leido;
        this.fechaEnvio = fechaEnvio;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getIdPostulacion() {
        return idPostulacion;
    }

    public void setIdPostulacion(int idPostulacion) {
        this.idPostulacion = idPostulacion;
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

    public String getRemitenteNombre() {
        return remitenteNombre;
    }

    public void setRemitenteNombre(String remitenteNombre) {
        this.remitenteNombre = remitenteNombre;
    }

    public String getRemitenteFoto() {
        return remitenteFoto;
    }

    public void setRemitenteFoto(String remitenteFoto) {
        this.remitenteFoto = remitenteFoto;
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
