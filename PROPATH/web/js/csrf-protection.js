/**
 * PROPATH - Interceptor automático de protección CSRF.
 * Lee el token de sesión desde la cookie PROPATH_CSRF y lo adjunta automáticamente a:
 *  1) Todas las peticiones window.fetch() POST/PUT/DELETE del mismo origen (header X-CSRF-Token).
 *  2) Todos los formularios HTML method="POST" (campo oculto csrfToken o query param en multipart).
 */
(function (window, document) {
    'use strict';

    if (window.__propathCsrfInitialized) return;
    window.__propathCsrfInitialized = true;

    function getCsrfToken() {
        const match = document.cookie.match(/(?:^|;\s*)PROPATH_CSRF=([^;]+)/);
        return match ? decodeURIComponent(match[1]) : '';
    }

    // 1. Interceptor transparente para fetch()
    const originalFetch = window.fetch;
    if (typeof originalFetch === 'function') {
        window.fetch = function (input, init) {
            const opts = init ? Object.assign({}, init) : {};
            const method = (opts.method || (input && input.method) || 'GET').toUpperCase();
            if (method === 'POST' || method === 'PUT' || method === 'DELETE') {
                const token = getCsrfToken();
                if (token) {
                    const headers = new Headers(opts.headers || (input && input.headers) || {});
                    if (!headers.has('X-CSRF-Token')) {
                        headers.set('X-CSRF-Token', token);
                    }
                    opts.headers = headers;
                }
            }
            return originalFetch.call(this, input, opts);
        };
    }

    // 2. Inyección automática en todos los formularios POST
    function asegurarTokenEnFormulario(form) {
        if (!form || (form.method || '').toUpperCase() !== 'POST') return;
        const token = getCsrfToken();
        if (!token) return;

        const enc = (form.enctype || form.getAttribute('enctype') || '').toLowerCase();
        if (enc.indexOf('multipart/form-data') !== -1) {
            const action = form.getAttribute('action') || '';
            if (action && action.indexOf('csrfToken=') === -1) {
                const sep = action.indexOf('?') === -1 ? '?' : '&';
                form.setAttribute('action', action + sep + 'csrfToken=' + encodeURIComponent(token));
            }
        } else {
            let input = form.querySelector('input[name="csrfToken"]');
            if (!input) {
                input = document.createElement('input');
                input.type = 'hidden';
                input.name = 'csrfToken';
                form.appendChild(input);
            }
            input.value = token;
        }
    }

    document.addEventListener('submit', function (e) {
        if (e.target && e.target.tagName === 'FORM') {
            asegurarTokenEnFormulario(e.target);
        }
    }, true);

    document.addEventListener('DOMContentLoaded', function () {
        document.querySelectorAll('form').forEach(asegurarTokenEnFormulario);
    });

    // También soportar form.submit() programático
    const originalFormSubmit = HTMLFormElement.prototype.submit;
    HTMLFormElement.prototype.submit = function () {
        asegurarTokenEnFormulario(this);
        return originalFormSubmit.call(this);
    };
})(window, document);
