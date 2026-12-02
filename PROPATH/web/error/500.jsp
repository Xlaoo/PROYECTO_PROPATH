<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error del servidor (500) | ProPath</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #f8fafc 0%, #fef2f2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Inter', system-ui, -apple-system, sans-serif;
        }
        .error-card {
            max-width: 480px;
            border: 1px solid #fecaca;
            border-radius: 1.25rem;
            box-shadow: 0 20px 45px rgba(15, 23, 42, 0.08);
        }
    </style>
</head>
<body class="p-3">
    <div class="card error-card bg-white p-4 p-md-5 text-center">
        <div class="mb-3">
            <span class="d-inline-flex align-items-center justify-content-center rounded-circle bg-danger-subtle text-danger" style="width: 72px; height: 72px;">
                <i class="bi bi-exclamation-triangle fs-1"></i>
            </span>
        </div>
        <h1 class="display-5 fw-bold text-danger mb-1">500</h1>
        <h2 class="h5 fw-bold text-dark mb-2">Ocurrió un inconveniente inesperado</h2>
        <p class="text-muted small mb-4">
            No pudimos completar tu solicitud en este momento. Por favor intenta nuevamente o regresa al inicio.
        </p>
        <div class="d-flex justify-content-center gap-2 flex-wrap">
            <a href="${pageContext.request.contextPath}/" class="btn btn-primary rounded-pill px-4">
                <i class="bi bi-house-door me-1"></i>Ir al inicio
            </a>
            <button type="button" onclick="history.back()" class="btn btn-outline-secondary rounded-pill px-4">
                <i class="bi bi-arrow-left me-1"></i>Volver atrás
            </button>
        </div>
    </div>
</body>
</html>

