CREATE DATABASE  IF NOT EXISTS `propath_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `propath_db`;
-- MySQL dump 10.13  Distrib 8.0.43, for Win64 (x86_64)
--
-- Host: localhost    Database: propath_db
-- ------------------------------------------------------
-- Server version	9.4.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `administradores`
--

DROP TABLE IF EXISTS `administradores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `administradores` (
  `id_administrador` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int NOT NULL,
  `cargo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Administrador General',
  PRIMARY KEY (`id_administrador`),
  UNIQUE KEY `id_usuario` (`id_usuario`),
  CONSTRAINT `fk_administradores_usuarios` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `administradores`
--

LOCK TABLES `administradores` WRITE;
/*!40000 ALTER TABLE `administradores` DISABLE KEYS */;
INSERT INTO `administradores` VALUES (1,60,'Administrador Principal');
/*!40000 ALTER TABLE `administradores` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `catalogo_carreras`
--

DROP TABLE IF EXISTS `catalogo_carreras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `catalogo_carreras` (
  `id_carrera` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `area` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'General',
  `estado` enum('ACTIVO','INACTIVO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  `fecha_registro` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_carrera`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `catalogo_carreras`
--

LOCK TABLES `catalogo_carreras` WRITE;
/*!40000 ALTER TABLE `catalogo_carreras` DISABLE KEYS */;
INSERT INTO `catalogo_carreras` VALUES (1,'Ingeniería de Sistemas','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(2,'Ingeniería de Software','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(3,'Ciencias de la Computación','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(4,'Ingeniería Industrial','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(5,'Ingeniería Electrónica','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(6,'Ingeniería de Telecomunicaciones','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(7,'Ingeniería Civil','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(8,'Ingeniería Mecánica','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(9,'Ingeniería Ambiental','Ingeniería y Tecnología','ACTIVO','2026-11-28 22:18:19'),(10,'Administración de Empresas','Ciencias Empresariales','ACTIVO','2026-11-28 22:18:19'),(11,'Contabilidad y Finanzas','Ciencias Empresariales','ACTIVO','2026-11-28 22:18:19'),(12,'Economía','Ciencias Empresariales','ACTIVO','2026-11-28 22:18:19'),(13,'Marketing y Negocios Internacionales','Ciencias Empresariales','ACTIVO','2026-11-28 22:18:19'),(14,'Gestión de Recursos Humanos','Ciencias Empresariales','ACTIVO','2026-11-28 22:18:19'),(15,'Derecho','Ciencias Sociales y Jurídicas','ACTIVO','2026-11-28 22:18:19'),(16,'Psicología','Ciencias de la Salud','ACTIVO','2026-11-28 22:18:19'),(17,'Ciencias de la Comunicación','Humanidades y Comunicación','ACTIVO','2026-11-28 22:18:19'),(18,'Diseño Gráfico y Publicitario','Humanidades y Comunicación','ACTIVO','2026-11-28 22:18:19'),(19,'Arquitectura y Urbanismo','Arquitectura y Construcción','ACTIVO','2026-11-28 22:18:19'),(20,'Medicina Humana','Ciencias de la Salud','ACTIVO','2026-11-28 22:18:19'),(21,'Enfermería','Ciencias de la Salud','ACTIVO','2026-11-28 22:18:19'),(22,'Nutrición y Dietética','Ciencias de la Salud','ACTIVO','2026-11-28 22:18:19'),(23,'Turismo y Hotelería','Ciencias Empresariales','ACTIVO','2026-11-28 22:18:19'),(24,'Educación','Educación','ACTIVO','2026-11-28 22:18:19');
/*!40000 ALTER TABLE `catalogo_carreras` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `catalogo_universidades`
--

DROP TABLE IF EXISTS `catalogo_universidades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `catalogo_universidades` (
  `id_universidad` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `siglas` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo` enum('PUBLICA','PRIVADA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PRIVADA',
  `estado` enum('ACTIVO','INACTIVO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  `fecha_registro` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_universidad`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `catalogo_universidades`
--

LOCK TABLES `catalogo_universidades` WRITE;
/*!40000 ALTER TABLE `catalogo_universidades` DISABLE KEYS */;
INSERT INTO `catalogo_universidades` VALUES (1,'Universidad Nacional Mayor de San Marcos','UNMSM','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(2,'Universidad Nacional de Ingeniería','UNI','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(3,'Pontificia Universidad Católica del Perú','PUCP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(4,'Universidad Nacional Federico Villarreal','UNFV','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(5,'Universidad Peruana de Ciencias Aplicadas','UPC','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(6,'Universidad Tecnológica del Perú','UTP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(7,'Universidad de Lima','ULIMA','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(8,'Universidad San Ignacio de Loyola','USIL','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(9,'Universidad de Piura','UDEP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(10,'Universidad Nacional Agraria La Molina','UNALM','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(11,'Universidad Nacional de San Agustín de Arequipa','UNSA','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(12,'Universidad Nacional de San Antonio Abad del Cusco','UNSAAC','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(13,'Universidad Nacional de Trujillo','UNT','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(14,'Universidad Nacional del Callao','UNAC','PUBLICA','ACTIVO','2026-11-28 22:18:19'),(15,'Universidad Peruana Cayetano Heredia','UPCH','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(16,'Universidad Ricardo Palma','URP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(17,'Universidad San Martín de Porres','USMP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(18,'Universidad Católica San Pablo','UCSP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(19,'Universidad Católica de Santa María','UCSM','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(20,'Universidad Continental','UC','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(21,'Universidad Científica del Sur','UCSUR','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(22,'Universidad del Pacífico','UP','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(23,'Universidad ESAN','UESAN','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(24,'Universidad Privada del Norte','UPN','PRIVADA','ACTIVO','2026-11-28 22:18:19'),(25,'Universidad César Vallejo','UCV','PRIVADA','ACTIVO','2026-11-28 22:18:19');
/*!40000 ALTER TABLE `catalogo_universidades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_postulacion_mensajes`
--

DROP TABLE IF EXISTS `chat_postulacion_mensajes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_postulacion_mensajes` (
  `id_mensaje` int NOT NULL AUTO_INCREMENT,
  `id_postulacion` int NOT NULL,
  `remitente_tipo` enum('EMPRESA','ESTUDIANTE') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `remitente_id` int NOT NULL,
  `mensaje` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `leido` tinyint(1) NOT NULL DEFAULT '0',
  `fecha_envio` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_mensaje`),
  KEY `idx_chat_post` (`id_postulacion`,`fecha_envio`),
  CONSTRAINT `chat_postulacion_mensajes_ibfk_1` FOREIGN KEY (`id_postulacion`) REFERENCES `postulaciones` (`id_postulacion`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_postulacion_mensajes`
--

LOCK TABLES `chat_postulacion_mensajes` WRITE;
/*!40000 ALTER TABLE `chat_postulacion_mensajes` DISABLE KEYS */;
/*!40000 ALTER TABLE `chat_postulacion_mensajes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_soporte_conversaciones`
--

DROP TABLE IF EXISTS `chat_soporte_conversaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_soporte_conversaciones` (
  `id_conversacion` int NOT NULL AUTO_INCREMENT,
  `id_empresa` int NOT NULL,
  `asunto` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ABIERTA','CERRADA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ABIERTA',
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_conversacion`),
  KEY `idx_soporte_emp` (`id_empresa`,`fecha_actualizacion`),
  CONSTRAINT `chat_soporte_conversaciones_ibfk_1` FOREIGN KEY (`id_empresa`) REFERENCES `empresas` (`id_empresa`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_soporte_conversaciones`
--

LOCK TABLES `chat_soporte_conversaciones` WRITE;
/*!40000 ALTER TABLE `chat_soporte_conversaciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `chat_soporte_conversaciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_soporte_mensajes`
--

DROP TABLE IF EXISTS `chat_soporte_mensajes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_soporte_mensajes` (
  `id_mensaje` int NOT NULL AUTO_INCREMENT,
  `id_conversacion` int NOT NULL,
  `remitente_tipo` enum('EMPRESA','ADMIN') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `remitente_id` int NOT NULL,
  `nombre_remitente` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `mensaje` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `leido` tinyint(1) NOT NULL DEFAULT '0',
  `fecha_envio` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_mensaje`),
  KEY `idx_soporte_msg` (`id_conversacion`,`fecha_envio`),
  CONSTRAINT `chat_soporte_mensajes_ibfk_1` FOREIGN KEY (`id_conversacion`) REFERENCES `chat_soporte_conversaciones` (`id_conversacion`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_soporte_mensajes`
--

LOCK TABLES `chat_soporte_mensajes` WRITE;
/*!40000 ALTER TABLE `chat_soporte_mensajes` DISABLE KEYS */;
/*!40000 ALTER TABLE `chat_soporte_mensajes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `codigos_verificacion_correo`
--

DROP TABLE IF EXISTS `codigos_verificacion_correo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `codigos_verificacion_correo` (
  `id_codigo` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int NOT NULL,
  `correo_actual` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nuevo_correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `codigo_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `intentos_restantes` int NOT NULL DEFAULT '5',
  `estado` enum('PENDIENTE','USADO','EXPIRADO','BLOQUEADO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_expiracion` timestamp NOT NULL DEFAULT ((now() + interval 10 minute)),
  PRIMARY KEY (`id_codigo`),
  KEY `idx_usuario_estado` (`id_usuario`,`estado`),
  KEY `idx_nuevo_correo` (`nuevo_correo`),
  CONSTRAINT `fk_codigos_usuarios` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `codigos_verificacion_correo`
--

LOCK TABLES `codigos_verificacion_correo` WRITE;
/*!40000 ALTER TABLE `codigos_verificacion_correo` DISABLE KEYS */;
INSERT INTO `codigos_verificacion_correo` VALUES (3,60,'rafitorosalespapuico99@gmail.com','rafarosalespapuico@gmail.com','$2a$10$PYO30xnU3uXdAGiHv/QrOOu5TL9E1UFPo3rflHFphDeVE4rgHTGTq',5,'USADO','2026-11-12 08:28:52','2026-11-12 08:29:52');
/*!40000 ALTER TABLE `codigos_verificacion_correo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `control_intentos_login`
--

DROP TABLE IF EXISTS `control_intentos_login`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `control_intentos_login` (
  `id_intento` int NOT NULL AUTO_INCREMENT,
  `identificador` varchar(150) NOT NULL,
  `ip_origen` varchar(45) NOT NULL,
  `intentos_fallidos` int NOT NULL DEFAULT '0',
  `fecha_bloqueo` timestamp NULL DEFAULT NULL,
  `fecha_ultimo_intento` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_intento`),
  UNIQUE KEY `uq_identificador` (`identificador`),
  KEY `idx_identificador` (`identificador`),
  KEY `idx_ip` (`ip_origen`),
  KEY `idx_bloqueo` (`fecha_bloqueo`)
) ENGINE=InnoDB AUTO_INCREMENT=218 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `control_intentos_login`
--

LOCK TABLES `control_intentos_login` WRITE;
/*!40000 ALTER TABLE `control_intentos_login` DISABLE KEYS */;
INSERT INTO `control_intentos_login` VALUES (157,'rafitorosalespapuico92@gmail.com','0:0:0:0:0:0:0:1',5,'2026-12-02 15:29:45','2026-12-02 15:14:45'),(162,'rosalespapuicorafa@gmail.com','0:0:0:0:0:0:0:1',1,NULL,'2026-12-02 15:16:18'),(164,'rafitorosalespapuico99@gmail.com','0:0:0:0:0:0:0:1',3,NULL,'2026-12-02 17:04:22'),(186,'perucoro0@gmail.com','0:0:0:0:0:0:0:1',2,NULL,'2026-12-02 17:43:04'),(194,'perucop0@gmail.com','0:0:0:0:0:0:0:1',2,NULL,'2026-12-02 17:55:33'),(212,'rafaelrosalespapuico@gmail.com','0:0:0:0:0:0:0:1',3,NULL,'2026-12-03 01:10:14');
/*!40000 ALTER TABLE `control_intentos_login` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `documentos_estudiante`
--

DROP TABLE IF EXISTS `documentos_estudiante`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `documentos_estudiante` (
  `id_documento` int NOT NULL AUTO_INCREMENT,
  `id_estudiante` int NOT NULL,
  `tipo_documento` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CV',
  `nombre_archivo` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `archivo_ruta` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tamanio_bytes` bigint NOT NULL,
  `content_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'application/pdf',
  `fecha_subida` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_documento`),
  KEY `fk_documentos_estudiante` (`id_estudiante`),
  CONSTRAINT `fk_documentos_estudiante` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiantes` (`id_estudiante`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `documentos_estudiante`
--

LOCK TABLES `documentos_estudiante` WRITE;
/*!40000 ALTER TABLE `documentos_estudiante` DISABLE KEYS */;
INSERT INTO `documentos_estudiante` VALUES (9,70,'CV','226434SIST1402A.pdf','cv_estudiante_70_b23c9be922.pdf',324513,'application/pdf','2026-10-22 15:18:14'),(10,71,'CV','Cuestionario_Inclusion_6_Semanas.pdf','cv_estudiante_71_08934eca2a.pdf',182397,'application/pdf','2026-10-22 18:56:28'),(11,72,'CV','Servicio_Desinteresado_10_Diapositivas.pdf','cv_estudiante_72_9104278e70.pdf',122615,'application/pdf','2026-10-22 21:00:05'),(12,136,'CV','SWD T3 - Enunciado.pdf','cv_estudiante_136_acfb31ac75.pdf',68540,'application/pdf','2026-11-12 17:55:27'),(13,137,'CERTIFICADO','Gemini_Generated_Image_7lg6a37lg6a37lg6(1).jpg','doc_certificado_137_ea6667dbfa.jpg',314823,'image/jpeg','2026-11-27 03:09:46'),(14,137,'CV','CVVV(Beatriz rosas tito).pdf','cv_estudiante_137_0f8050b5ff.pdf',576663,'application/pdf','2026-12-02 17:14:07'),(21,137,'PORTAFOLIO','SWAD T3 20262.pdf','doc_portafolio_137_bc2ba79204.pdf',101032,'application/pdf','2026-12-02 17:14:34');
/*!40000 ALTER TABLE `documentos_estudiante` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `empresas`
--

DROP TABLE IF EXISTS `empresas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `empresas` (
  `id_empresa` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int NOT NULL,
  `razon_social` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ruc` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `direccion` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `estado` enum('PENDIENTE','APROBADA','RECHAZADA','SUSPENDIDA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'PENDIENTE',
  PRIMARY KEY (`id_empresa`),
  UNIQUE KEY `id_usuario` (`id_usuario`),
  UNIQUE KEY `ruc` (`ruc`),
  CONSTRAINT `empresas_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=113 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `empresas`
--

LOCK TABLES `empresas` WRITE;
/*!40000 ALTER TABLE `empresas` DISABLE KEYS */;
INSERT INTO `empresas` VALUES (54,237,'INCLUCITA SAC','20725218281','01-3123121','Av. San Martin 123','Somos mejores si trabajamos juntos','APROBADA'),(55,238,'Ingenieros SAC','20111111112','01-2005122','Jr. Ayacucho','Tu puedes ser uno de nosotros...','PENDIENTE'),(80,375,'CrediPlus SAC','20725221212','01-2012311','Jr. Argentina','Siempre a un paso para llegar al exito..','APROBADA'),(84,392,'Innova Tech S.A.C.','20601234567','912345678','Av. Javier Prado 1234','Desarrollo de software','PENDIENTE'),(86,399,'CloudTech Solutions SAC','20179272301','014445555','Av. Central 500','Consultoria en la nube','PENDIENTE'),(105,487,'tech','21231232122','999989821','MZ.38C LT.08 ASENT. H BAYOVAR III SECTOR','elmejor','APROBADA'),(112,509,'Companig SAC','21232112212','999921123','Jirón Tiziano 100, San Borja, Perú','Somos la mejor empresa que apoya mucho a que puedan seguir su camino....','PENDIENTE');
/*!40000 ALTER TABLE `empresas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `entrevistas`
--

DROP TABLE IF EXISTS `entrevistas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `entrevistas` (
  `id_entrevista` int NOT NULL AUTO_INCREMENT,
  `id_postulacion` int NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `modalidad` enum('VIRTUAL','PRESENCIAL') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `enlace_lugar` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('PENDIENTE','PROGRAMADA','CONFIRMADA','REALIZADA','CANCELADA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PROGRAMADA',
  `observaciones` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_entrevista`),
  KEY `fk_entrevista_postulacion` (`id_postulacion`),
  CONSTRAINT `fk_entrevista_postulacion` FOREIGN KEY (`id_postulacion`) REFERENCES `postulaciones` (`id_postulacion`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `entrevistas`
--

LOCK TABLES `entrevistas` WRITE;
/*!40000 ALTER TABLE `entrevistas` DISABLE KEYS */;
INSERT INTO `entrevistas` VALUES (4,30,'2026-10-28','17:30:00','VIRTUAL','https://meet.google.com/tum-saxn-frf','PROGRAMADA','rafas','2026-10-22 21:17:34');
/*!40000 ALTER TABLE `entrevistas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estudiantes`
--

DROP TABLE IF EXISTS `estudiantes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `estudiantes` (
  `id_estudiante` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int NOT NULL,
  `dni` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `apellidos` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombres` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `universidad` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `carrera` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ciclo` int DEFAULT NULL,
  `telefono` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cv` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto_perfil` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_estudiante`),
  UNIQUE KEY `id_usuario` (`id_usuario`),
  UNIQUE KEY `dni` (`dni`),
  CONSTRAINT `estudiantes_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=152 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estudiantes`
--

LOCK TABLES `estudiantes` WRITE;
/*!40000 ALTER TABLE `estudiantes` DISABLE KEYS */;
INSERT INTO `estudiantes` VALUES (40,235,NULL,'Exposicion','EstudianteTest','UPN','Ingenieria de Sistemas',6,'999111222',NULL,NULL),(41,236,NULL,'Vega','Hugo','UPC','Medicina',4,'912321123',NULL,NULL),(70,374,NULL,'Mendoza','Jose','UNI','Ingenieria industrial',5,'999123213','226434SIST1402A.pdf',NULL),(71,376,NULL,'Mendoza','josue','UNI','Ingenieria de Software',7,'999123113','Cuestionario_Inclusion_6_Semanas.pdf',NULL),(72,377,NULL,'rosales','Hugo','UCV','Ingenieria ambiental',3,'981297940','Servicio_Desinteresado_10_Diapositivas.pdf',NULL),(80,391,NULL,'Perez Gomez','Carlos','UPN','Ingenieria de Sistemas',7,'987654321','',NULL),(84,398,NULL,'Mendoza Vega','Carlos','UPN','Ingenieria de Sistemas',8,'987654321','',NULL),(88,405,NULL,'Gomez','Test Alumno Web','Universidad Nacional','Ingenieria de Software',8,'999999991','',NULL),(136,486,'77777777','Rosales','Rafael','UPN','Ingenieria de Sistemas',8,'999999999','SWD T3 - Enunciado.pdf',NULL),(137,488,'66666666','rosales','rafa','Universidad de Lima','Ingeniería de Sistemas',10,'945254252','CVVV(Beatriz rosas tito).pdf','foto_est_137_12734d7e5e.png'),(140,491,'99999999','Multains','Xlafo','Universidad César Vallejo','Ingeniería de Software',8,'999999999','','foto_est_140_0a7587f92f.png'),(141,492,'74385241','Delgado de la flor','Luz','Universidad Privada del Norte','Ingeniería de Sistemas',8,'963852741','',NULL),(151,508,'12132123','Rosasrt','Rafael','Universidad de Lima','Ingeniería Civil',4,'999999999','',NULL);
/*!40000 ALTER TABLE `estudiantes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `historial_actividad`
--

DROP TABLE IF EXISTS `historial_actividad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historial_actividad` (
  `id_actividad` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int DEFAULT NULL,
  `rol` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SISTEMA',
  `modulo` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `accion` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_origen` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_actividad`),
  KEY `idx_hist_usuario` (`id_usuario`),
  KEY `idx_hist_rol` (`rol`),
  KEY `idx_hist_modulo` (`modulo`),
  KEY `idx_hist_fecha` (`fecha_registro`),
  CONSTRAINT `fk_hist_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `historial_actividad`
--

LOCK TABLES `historial_actividad` WRITE;
/*!40000 ALTER TABLE `historial_actividad` DISABLE KEYS */;
INSERT INTO `historial_actividad` VALUES (3,509,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafitorosalespapuico92@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 15:13:13'),(4,491,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafitorosalespapuico99@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 15:23:03'),(5,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 15:58:05'),(6,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 15:58:38'),(7,60,'ADMIN','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafarosalespapuico@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 16:06:31'),(8,60,'ADMIN','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafarosalespapuico@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 16:44:51'),(9,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 16:45:48'),(10,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 16:47:54'),(11,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 16:58:59'),(12,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:00:15'),(13,60,'ADMIN','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafarosalespapuico@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:05:18'),(14,488,'ESTUDIANTE','FAVORITOS','GUARDAR_FAVORITO','Guardó en favoritas la oferta #117: Practicante para practicas pre profesionales','0:0:0:0:0:0:0:1','2026-12-02 17:16:29'),(15,488,'ESTUDIANTE','FAVORITOS','QUITAR_FAVORITO','Quitó de favoritas la oferta #117: Practicante para practicas pre profesionales','0:0:0:0:0:0:0:1','2026-12-02 17:16:56'),(16,488,'ESTUDIANTE','FAVORITOS','GUARDAR_FAVORITO','Guardó en favoritas la oferta #117: Practicante para practicas pre profesionales','0:0:0:0:0:0:0:1','2026-12-02 17:17:21'),(17,488,'ESTUDIANTE','FAVORITOS','QUITAR_FAVORITO','Quitó de favoritas la oferta #117: Practicante para practicas pre profesionales','0:0:0:0:0:0:0:1','2026-12-02 17:17:31'),(18,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:34:07'),(19,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:34:52'),(20,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:43:51'),(21,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:50:49'),(22,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:55:59'),(23,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 17:57:52'),(24,488,'ESTUDIANTE','FAVORITOS','GUARDAR_FAVORITO','Guardó en favoritas la oferta #117: Practicante para practicas pre profesionales','0:0:0:0:0:0:0:1','2026-12-02 18:04:36'),(25,488,'ESTUDIANTE','FAVORITOS','GUARDAR_FAVORITO','Guardó en favoritas la oferta #116: Recursos humanos','0:0:0:0:0:0:0:1','2026-12-02 18:07:54'),(26,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:13:21'),(27,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:13:54'),(28,488,'ESTUDIANTE','FAVORITOS','QUITAR_FAVORITO','Quitó de favoritas la oferta #117: Practicante para practicas pre profesionales','0:0:0:0:0:0:0:1','2026-12-02 18:14:33'),(29,488,'ESTUDIANTE','FAVORITOS','QUITAR_FAVORITO','Quitó de favoritas la oferta #116: Recursos humanos','0:0:0:0:0:0:0:1','2026-12-02 18:14:34'),(30,488,'ESTUDIANTE','POSTULACIONES','POSTULAR_OFERTA','Postuló a la oferta #116: Recursos humanos','0:0:0:0:0:0:0:1','2026-12-02 18:19:08'),(31,488,'ESTUDIANTE','POSTULACIONES','POSTULAR_OFERTA','Postuló a la oferta #116: Recursos humanos','0:0:0:0:0:0:0:1','2026-12-02 18:22:34'),(32,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:38:37'),(33,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:39:17'),(34,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:42:10'),(35,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:42:57'),(36,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:43:31'),(37,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:45:11'),(38,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:49:29'),(39,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 18:52:39'),(40,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:12:17'),(41,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:12:45'),(42,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:23:31'),(43,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:24:23'),(44,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:37:03'),(45,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:37:38'),(46,488,'ESTUDIANTE','FAVORITOS','GUARDAR_FAVORITO','Guardó en favoritas la oferta #116: Recursos humanos','0:0:0:0:0:0:0:1','2026-12-02 19:39:23'),(47,488,'ESTUDIANTE','FAVORITOS','QUITAR_FAVORITO','Quitó de favoritas la oferta #116: Recursos humanos','0:0:0:0:0:0:0:1','2026-12-02 19:40:17'),(48,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:48:32'),(49,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:49:45'),(50,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:58:17'),(51,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 19:59:11'),(52,488,'ESTUDIANTE','POSTULACIONES','POSTULAR_OFERTA','Postuló a la oferta #114: Asistente en TI','0:0:0:0:0:0:0:1','2026-12-02 19:59:29'),(53,488,'ESTUDIANTE','POSTULACIONES','POSTULAR_OFERTA','Postuló a la oferta #114: Asistente en TI','0:0:0:0:0:0:0:1','2026-12-02 20:02:22'),(54,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 20:09:26'),(55,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 20:11:20'),(56,60,'ADMIN','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafarosalespapuico@gmail.com)','0:0:0:0:0:0:0:1','2026-12-02 20:15:04'),(57,488,'ESTUDIANTE','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (gptplus139@gmail.com)','0:0:0:0:0:0:0:1','2026-12-03 00:45:21'),(58,487,'EMPRESA','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (perucorp0@gmail.com)','0:0:0:0:0:0:0:1','2026-12-03 00:45:47'),(59,60,'ADMIN','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafarosalespapuico@gmail.com)','0:0:0:0:0:0:0:1','2026-12-03 00:46:30'),(60,60,'ADMIN','AUTENTICACION','INICIO_SESION','Inicio de sesión exitoso (rafarosalespapuico@gmail.com)','0:0:0:0:0:0:0:1','2026-12-03 01:11:11');
/*!40000 ALTER TABLE `historial_actividad` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `oferta_carreras`
--

DROP TABLE IF EXISTS `oferta_carreras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `oferta_carreras` (
  `id_oferta` int NOT NULL,
  `id_carrera` int NOT NULL,
  PRIMARY KEY (`id_oferta`,`id_carrera`),
  KEY `fk_oferta_carreras_carrera` (`id_carrera`),
  CONSTRAINT `fk_oferta_carreras_carrera` FOREIGN KEY (`id_carrera`) REFERENCES `catalogo_carreras` (`id_carrera`) ON DELETE CASCADE,
  CONSTRAINT `fk_oferta_carreras_oferta` FOREIGN KEY (`id_oferta`) REFERENCES `ofertas_practicas` (`id_oferta`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `oferta_carreras`
--

LOCK TABLES `oferta_carreras` WRITE;
/*!40000 ALTER TABLE `oferta_carreras` DISABLE KEYS */;
INSERT INTO `oferta_carreras` VALUES (53,1),(89,1),(114,1),(53,2),(89,2),(114,2),(116,11);
/*!40000 ALTER TABLE `oferta_carreras` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ofertas_favoritas`
--

DROP TABLE IF EXISTS `ofertas_favoritas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ofertas_favoritas` (
  `id_favorito` int NOT NULL AUTO_INCREMENT,
  `id_estudiante` int NOT NULL,
  `id_oferta` int NOT NULL,
  `fecha_guardado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_favorito`),
  UNIQUE KEY `uq_favorito_est_oferta` (`id_estudiante`,`id_oferta`),
  KEY `idx_fav_estudiante` (`id_estudiante`),
  KEY `idx_fav_oferta` (`id_oferta`),
  CONSTRAINT `fk_fav_estudiante` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiantes` (`id_estudiante`) ON DELETE CASCADE,
  CONSTRAINT `fk_fav_oferta` FOREIGN KEY (`id_oferta`) REFERENCES `ofertas_practicas` (`id_oferta`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ofertas_favoritas`
--

LOCK TABLES `ofertas_favoritas` WRITE;
/*!40000 ALTER TABLE `ofertas_favoritas` DISABLE KEYS */;
/*!40000 ALTER TABLE `ofertas_favoritas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ofertas_practicas`
--

DROP TABLE IF EXISTS `ofertas_practicas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ofertas_practicas` (
  `id_oferta` int NOT NULL AUTO_INCREMENT,
  `id_empresa` int NOT NULL,
  `titulo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `requisitos` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `carrera` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `modalidad` enum('PRESENCIAL','VIRTUAL','HIBRIDA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `vacantes` int NOT NULL,
  `fecha_publicacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_limite` date NOT NULL,
  `estado` enum('PENDIENTE','ACTIVA','RECHAZADA','CERRADA','INACTIVA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'PENDIENTE',
  `ubicacion` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remuneracion` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ciclo_convocatoria` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_oferta`),
  KEY `id_empresa` (`id_empresa`),
  CONSTRAINT `ofertas_practicas_ibfk_1` FOREIGN KEY (`id_empresa`) REFERENCES `empresas` (`id_empresa`)
) ENGINE=InnoDB AUTO_INCREMENT=124 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ofertas_practicas`
--

LOCK TABLES `ofertas_practicas` WRITE;
/*!40000 ALTER TABLE `ofertas_practicas` DISABLE KEYS */;
INSERT INTO `ofertas_practicas` VALUES (53,80,'Practicante de Desarrollo Java','Siempre a un paso para llegar al exito..','- Estudiante de los ?ltimos ciclos de Ingenier?a de Sistemas, Ingenier?a de Software, Inform?tica o carreras afines.\\r\\n- Conocimientos b?sicos de Java y programaci?n orientada a objetos.\\r\\n- Conocimientos de bases de datos MySQL y consultas SQL.\\r\\n- Conocimientos b?sicos de desarrollo de aplicaciones web y servicios REST.\\r\\n- Inter?s en el desarrollo y mantenimiento de sistemas de gesti?n de cr?ditos.\\r\\n- Capacidad para apoyar en m?dulos de solicitudes de cr?dito, evaluaci?n crediticia y seguimiento de pagos.\\r\\n- Conocimientos b?sicos de Git y control de versiones (deseable).\\r\\n- Responsabilidad, trabajo en equipo, capacidad de an?lisis y disposici?n para aprender.\\r\\n- Tambien ser un chico desiplinado y sin tener problemas de horarios','Ingeniería de Sistemas / Ingeniería de Software','VIRTUAL',4,'2026-10-22 07:19:46','2026-11-30','CERRADA','Miraflores, Lima','S/ 520',1),(89,80,'Practicante de Desarrollo Java','Es una oferta laboral espectacular','si quieres ser parte de nuestra empresa neceistas saber estos requisitos','Ingeniería de Sistemas, Ingeniería de Software','VIRTUAL',2,'2026-10-30 16:32:50','2026-11-03','CERRADA','San juan de Miraflores,Lima','700',1),(114,105,'Asistente en TI','Realizara instalaciones en redes y dar soporte  a las personas de la empresa cuando lo solicitan','octavo ciclo en adelante o egresado de la carrera, tener conocimientos previos y preparados, S/E en temas de trabajos','Ingenieria de sistemas/ Ingenieria de software/ Ciberseguridad/ o alguna carrera relacionada a sistemas','PRESENCIAL',3,'2026-11-27 03:36:18','2026-12-15','ACTIVA','Miraflores, Lima','700',3),(116,105,'Recursos humanos','bla bla bla','Ser listo','Contabilidad y Finanzas','PRESENCIAL',3,'2026-11-28 23:29:55','2026-12-11','CERRADA','San Juan De Lurigancho','1500.00',5);
/*!40000 ALTER TABLE `ofertas_practicas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `postulaciones`
--

DROP TABLE IF EXISTS `postulaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `postulaciones` (
  `id_postulacion` int NOT NULL AUTO_INCREMENT,
  `id_estudiante` int NOT NULL,
  `id_oferta` int NOT NULL,
  `fecha_postulacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` enum('POSTULADO','EN_REVISION','SELECCIONADO','NO_SELECCIONADO','RETIRADO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'POSTULADO',
  `motivo_rechazo` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `primer_mensaje_enviado` tinyint(1) NOT NULL DEFAULT '0',
  `ciclo_convocatoria` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_postulacion`),
  UNIQUE KEY `uq_estudiante_oferta_ciclo` (`id_estudiante`,`id_oferta`,`ciclo_convocatoria`),
  KEY `id_oferta` (`id_oferta`),
  KEY `idx_post_estudiante` (`id_estudiante`),
  CONSTRAINT `postulaciones_ibfk_1` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiantes` (`id_estudiante`),
  CONSTRAINT `postulaciones_ibfk_2` FOREIGN KEY (`id_oferta`) REFERENCES `ofertas_practicas` (`id_oferta`)
) ENGINE=InnoDB AUTO_INCREMENT=86 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `postulaciones`
--

LOCK TABLES `postulaciones` WRITE;
/*!40000 ALTER TABLE `postulaciones` DISABLE KEYS */;
INSERT INTO `postulaciones` VALUES (28,71,53,'2026-10-22 18:56:48','SELECCIONADO','Prueba motivo',0,1),(30,70,53,'2026-10-22 21:10:21','SELECCIONADO',NULL,0,1),(49,72,53,'2026-10-30 13:46:00','POSTULADO',NULL,0,1),(64,70,89,'2026-10-30 19:08:21','POSTULADO',NULL,0,1),(85,137,114,'2026-12-02 20:02:22','POSTULADO',NULL,0,3);
/*!40000 ALTER TABLE `postulaciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reportes_ofertas`
--

DROP TABLE IF EXISTS `reportes_ofertas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reportes_ofertas` (
  `id_reporte` int NOT NULL AUTO_INCREMENT,
  `id_oferta` int NOT NULL,
  `id_estudiante` int NOT NULL,
  `motivo` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('PENDIENTE','REVISADO','OFERTA_CERRADA','DESCARTADO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `respuesta_admin` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_reporte` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_revision` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id_reporte`),
  UNIQUE KEY `uq_reporte_est_oferta` (`id_estudiante`,`id_oferta`),
  KEY `idx_rep_oferta` (`id_oferta`),
  KEY `idx_rep_estado` (`estado`),
  CONSTRAINT `fk_rep_estudiante` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiantes` (`id_estudiante`) ON DELETE CASCADE,
  CONSTRAINT `fk_rep_oferta` FOREIGN KEY (`id_oferta`) REFERENCES `ofertas_practicas` (`id_oferta`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reportes_ofertas`
--

LOCK TABLES `reportes_ofertas` WRITE;
/*!40000 ALTER TABLE `reportes_ofertas` DISABLE KEYS */;
/*!40000 ALTER TABLE `reportes_ofertas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `respuestas_postulacion`
--

DROP TABLE IF EXISTS `respuestas_postulacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `respuestas_postulacion` (
  `id_respuesta` int NOT NULL AUTO_INCREMENT,
  `id_postulacion` int NOT NULL,
  `numero_pregunta` int NOT NULL,
  `pregunta` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `respuesta` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_respuesta`),
  UNIQUE KEY `uk_respuesta_pregunta` (`id_postulacion`,`numero_pregunta`),
  CONSTRAINT `fk_respuesta_postulacion` FOREIGN KEY (`id_postulacion`) REFERENCES `postulaciones` (`id_postulacion`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=469 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `respuestas_postulacion`
--

LOCK TABLES `respuestas_postulacion` WRITE;
/*!40000 ALTER TABLE `respuestas_postulacion` DISABLE KEYS */;
INSERT INTO `respuestas_postulacion` VALUES (25,28,1,'?Por qu? te interesa esta oportunidad?','sfasfa'),(26,28,2,'?Qu? conocimientos puedes aportar?','sfasf'),(27,28,3,'?Qu? herramientas o tecnolog?as manejas?','sfasf'),(28,28,4,'?Has desarrollado proyectos relacionados?','sfasf'),(29,28,5,'?Qu? esperas aprender?','asfas'),(30,28,6,'?Cu?l es tu disponibilidad horaria?','sdasd'),(31,28,7,'?Cu?les son tus principales fortalezas?','sdad'),(32,28,8,'?C?mo organizas tus responsabilidades?','sdasd'),(33,28,9,'?C?mo reaccionas ante un problema inesperado?','sdas'),(34,28,10,'?C?mo trabajas en equipo?','sdas'),(35,28,11,'?Qu? aspecto profesional deseas mejorar?','sdas'),(36,28,12,'?Cu?les son tus objetivos profesionales?','sdas'),(49,30,1,'?Por qu? te interesa esta oportunidad?','rasfras'),(50,30,2,'?Qu? conocimientos puedes aportar?','rasrar'),(51,30,3,'?Qu? herramientas o tecnolog?as manejas?','srara'),(52,30,4,'?Has desarrollado proyectos relacionados?','asrasr'),(53,30,5,'?Qu? esperas aprender?','srasr'),(54,30,6,'?Cu?l es tu disponibilidad horaria?','sarasr'),(55,30,7,'?Cu?les son tus principales fortalezas?','rasras'),(56,30,8,'?C?mo organizas tus responsabilidades?','srasr'),(57,30,9,'?C?mo reaccionas ante un problema inesperado?','asrasr'),(58,30,10,'?C?mo trabajas en equipo?','srar'),(59,30,11,'?Qu? aspecto profesional deseas mejorar?','asra'),(60,30,12,'?Cu?les son tus objetivos profesionales?','rasr'),(169,49,1,'Pregunta 1','sadas'),(170,49,2,'Pregunta 2','dasd'),(171,49,3,'Pregunta 3','sdasd'),(172,49,4,'Pregunta 4','sdas'),(173,49,5,'Pregunta 5','dasd'),(174,49,6,'Pregunta 6','sdas'),(175,49,7,'Pregunta 7','dasdas'),(176,49,8,'Pregunta 8','sdasd'),(177,49,9,'Pregunta 9','sdasd'),(178,49,10,'Pregunta 10','sadas'),(179,49,11,'Pregunta 11','dasdas'),(180,49,12,'Pregunta 12','dasdas'),(277,64,1,'Pregunta 1','Rafae'),(278,64,2,'Pregunta 2','sfasf'),(279,64,3,'Pregunta 3','fsafa'),(280,64,4,'Pregunta 4','fasfa'),(281,64,5,'Pregunta 5','fasfaf'),(282,64,6,'Pregunta 6','fffffffffff'),(283,64,7,'Pregunta 7','fasfas'),(284,64,8,'Pregunta 8','sfasfas'),(285,64,9,'Pregunta 9','sfafas'),(286,64,10,'Pregunta 10','fasfasf'),(287,64,11,'Pregunta 11','fasfasf'),(288,64,12,'Pregunta 12','asfasfasf'),(457,85,1,'Pregunta 1','asdas'),(458,85,2,'Pregunta 2','dasd'),(459,85,3,'Pregunta 3','sdasd'),(460,85,4,'Pregunta 4','asdas'),(461,85,5,'Pregunta 5','sdasd'),(462,85,6,'Pregunta 6','asdas'),(463,85,7,'Pregunta 7','dasdas'),(464,85,8,'Pregunta 8','sdasd'),(465,85,9,'Pregunta 9','asdasd'),(466,85,10,'Pregunta 10','asdas'),(467,85,11,'Pregunta 11','dasdas'),(468,85,12,'Pregunta 12','dasdas');
/*!40000 ALTER TABLE `respuestas_postulacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellidos` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `contrasena` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('ADMIN','EMPRESA','ESTUDIANTE') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ACTIVO','INACTIVO','BLOQUEADO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'ACTIVO',
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=510 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

LOCK TABLES `usuarios` WRITE;
/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
INSERT INTO `usuarios` VALUES (60,'Administrador','PROPATH','rafarosalespapuico@gmail.com','$2a$10$4X6kaE5HBt79p615jwc2xOXKBQ2kSRG0d5YCTnoaqoYeHfqRqSvDa','ADMIN','ACTIVO','2026-10-21 06:53:32'),(235,'EstudianteTest','Exposicion','estudiante.test99@upn.pe','$2a$10$zJu5TMtmU8Ywbx7D79TNWeWFyknNXK6ss7xuRanlXNUFKZ4ZKtLTS','ESTUDIANTE','ACTIVO','2026-10-22 00:22:27'),(236,'Hugo','Vega','N00377791@upn.pe','$2a$10$bukdPNL6dCEmPRXXKtv4puZAGk4ddBgjZYM0frSD9hr/eBlcmQpcS','ESTUDIANTE','ACTIVO','2026-10-22 00:46:44'),(237,'Rosalinda','Papuico','Corp@INCLUCITA.COM','$2a$10$Xxuka1zbAnz0FWrq7GnDKOCdYd1KurkDl5KTBgvKl2jN.N/jiA6y.','EMPRESA','ACTIVO','2026-10-22 00:53:06'),(238,'Maria','Mesas','SAS@Ingenieros.com','$2a$10$I6IXSujFma6G4UuL8Gl4P.noZ7atzoUjEpsxUsCsauCznPW4e7Q5S','EMPRESA','ACTIVO','2026-10-22 01:20:22'),(374,'Jose','Mendoza','rafael@gmail.com','$2a$10$tTvvqzRDeVMGT.vy1bgd8Opk42NP6XxU.8l00eJuxyzlKLdOp6eGa','ESTUDIANTE','ACTIVO','2026-10-22 06:25:52'),(375,'Rafa','Rosales','Tito@Credi.com','$2a$10$KP62R9polcTwdfpZ4lmdveANK58xec4RRLkzV7ONFKwcVXtTGueum','EMPRESA','ACTIVO','2026-10-22 06:34:12'),(376,'josue','Mendoza','Peru@gmail.com','$2a$10$YIDOTNm6Qr3bv4smgX58v.UyjdMWTLaB/nxiMU6OtKdfgkzNnOYm2','ESTUDIANTE','ACTIVO','2026-10-22 18:55:50'),(377,'Hugo','rosales','Rosales@gmail.com','$2a$10$LyAtZ0c7nDShogxehAmos.f.VhmSssk/72c5Cgav4ZbtLKvYRvjH6','ESTUDIANTE','ACTIVO','2026-10-22 20:59:42'),(391,'Carlos','Perez Gomez','carlos.test.fase5@upn.pe','$2a$10$4YbjQEm2DJgUGbd76VvEC.9m7od5EO0kigaPSdZrMUo8N/8GGVvWi','ESTUDIANTE','ACTIVO','2026-10-23 00:12:33'),(392,'Rodrigo','Alvarez','contacto.fase5@innovatech.pe','$2a$10$8ATclb.i3wqPVexPmZCoNuukLqrLK4Fssm1JdYMCRrkxseoVLBTx.','EMPRESA','ACTIVO','2026-10-23 00:20:20'),(398,'Carlos','Mendoza Vega','est.web.1792722959@upn.pe','$2a$10$LmxrkzdziD8S0klNQYfKye/CYGwhR39ojhoW2a0nbl0pBZgByovsi','ESTUDIANTE','ACTIVO','2026-10-23 02:35:59'),(399,'Maria','Lopez','emp.1792723019@cloudtech.pe','$2a$10$o58VqKGGU/BUIso0HbTbhORuTrcHOYND05LA6MZocuXyk0AFuQiqq','EMPRESA','ACTIVO','2026-10-23 02:36:59'),(405,'Test Alumno Web','Gomez','alumno.web.1792724293@propath.com','$2a$10$VJ4ugqTNbAiqCxo3gY4.Rujc5WYHOS85CUKd2RPs7eKGfNlJl6xPS','ESTUDIANTE','ACTIVO','2026-10-23 02:58:13'),(486,'Rafael','Rosales','rosalespapuicorafa@gmail.com','$2a$10$sIkwZXXirPLGQmrdvRyQ0emjoiJfzvLXNBNQ8qMyU8nNE.fNV2Qua','ESTUDIANTE','ACTIVO','2026-11-12 05:30:42'),(487,'Maria','rasfa','perucorp0@gmail.com','$2a$10$UMxuaxz74dVn1LLyVrZpo.fmyXh0BoXw9PmQOwehoMQxNGyUlQaRu','EMPRESA','ACTIVO','2026-11-12 06:19:50'),(488,'rafa','rosales','gptplus139@gmail.com','$2a$10$4kx8VT1DTTL02o86xEGJ/.kdtEOVrTzJn4LHmyXBQcFDjeFNUCPmi','ESTUDIANTE','ACTIVO','2026-11-12 18:24:27'),(491,'Xlafo','Multains','rafitorosalespapuico99@gmail.com','$2a$10$Syj99LORPDTdql7XQXcyZONBBv5W3N5jD/YNUvDeqeUFkM4m381cq','ESTUDIANTE','ACTIVO','2026-11-28 23:59:12'),(492,'Luz','Delgado de la flor','luzdelgadodelaflor7@gmail.com','$2a$10$lkM3vPjltsm2TV5SRL92.eOL.4jvEEnC1hM/xKVmyWsiCBdRY/tPG','ESTUDIANTE','ACTIVO','2026-12-02 00:55:08'),(508,'Rafael','Rosasrt','xlaforosalespapuico@gmail.com','$2a$10$lybi08sybAYk9UUi16edoO0IkjYmlEe8OpXHSA8CWr6cQ60JIrWqG','ESTUDIANTE','ACTIVO','2026-12-02 15:03:47'),(509,'Rafael','papuico','rafitorosalespapuico92@gmail.com','$2a$10$xy2dphNesLMkSA2GIQxQQuAMMr1V9BVNu6knnqvISUP2EQfFOAgJ6','EMPRESA','ACTIVO','2026-12-02 15:12:17');
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'propath_db'
--

--
-- Dumping routines for database 'propath_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-02 23:02:02
