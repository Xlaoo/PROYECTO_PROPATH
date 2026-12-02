/**
 * Capa de compatibilidad síncrona para Bootstrap 6.0.0-alpha.1 (ES Module).
 * Expone window.bootstrap.Modal y window.BootstrapModalCompat inmediatamente
 * antes de que se ejecuten scripts inline, y maneja data-bs-toggle="modal" / data-bs-dismiss="modal".
 */
(function () {
    'use strict';

    class BootstrapModalCompat {
        constructor(element, options) {
            this.element = typeof element === 'string' ? document.querySelector(element) : element;
            this.options = options || {};
            if (this.element) {
                BootstrapModalCompat._instances.set(this.element, this);
            }
        }

        show() {
            if (!this.element) return;
            if (this.element.classList.contains('show')) return;

            document.body.classList.add('modal-open');
            let backdrop = document.querySelector('.modal-backdrop');
            if (!backdrop) {
                backdrop = document.createElement('div');
                backdrop.className = 'modal-backdrop fade';
                document.body.appendChild(backdrop);
                setTimeout(() => backdrop.classList.add('show'), 10);
            }
            this.element.style.display = 'block';
            this.element.removeAttribute('aria-hidden');
            this.element.setAttribute('aria-modal', 'true');
            setTimeout(() => {
                this.element.classList.add('show');
                this.element.dispatchEvent(new Event('shown.bs.modal'));
            }, 10);
        }

        hide() {
            if (!this.element) return;
            this.element.classList.remove('show');
            const backdrops = document.querySelectorAll('.modal-backdrop');
            backdrops.forEach(backdrop => {
                backdrop.classList.remove('show');
                setTimeout(() => {
                    if (backdrop.parentNode) {
                        backdrop.parentNode.removeChild(backdrop);
                    }
                }, 150);
            });
            setTimeout(() => {
                this.element.style.display = 'none';
                this.element.setAttribute('aria-hidden', 'true');
                this.element.removeAttribute('aria-modal');
                const openModals = document.querySelectorAll('.modal.show');
                if (openModals.length === 0) {
                    document.body.classList.remove('modal-open');
                    document.body.style.overflow = '';
                }
                this.element.dispatchEvent(new Event('hidden.bs.modal'));
            }, 150);
        }

        static getInstance(el) {
            const elem = typeof el === 'string' ? document.querySelector(el) : el;
            return BootstrapModalCompat._instances.get(elem) || null;
        }

        static getOrCreateInstance(el, options) {
            return BootstrapModalCompat.getInstance(el) || new BootstrapModalCompat(el, options);
        }
    }

    BootstrapModalCompat._instances = new WeakMap();
    window.BootstrapModalCompat = BootstrapModalCompat;
    window.bootstrap = window.bootstrap || {};
    if (!window.bootstrap.Modal) {
        window.bootstrap.Modal = BootstrapModalCompat;
    }

    if (!window.__propathModalCompatBound) {
        window.__propathModalCompatBound = true;
        document.addEventListener('click', function (e) {
            const openBtn = e.target.closest('[data-bs-toggle="modal"][data-bs-target]');
            if (openBtn) {
                const targetSel = openBtn.getAttribute('data-bs-target');
                const modal = targetSel ? document.querySelector(targetSel) : null;
                if (modal) {
                    e.preventDefault();
                    BootstrapModalCompat.getOrCreateInstance(modal).show();
                }
                return;
            }
            const dismissBtn = e.target.closest('[data-bs-dismiss="modal"], [data-bs-dismiss="dialog"]');
            if (dismissBtn) {
                const modal = dismissBtn.closest('.modal');
                if (modal) {
                    BootstrapModalCompat.getOrCreateInstance(modal).hide();
                }
            }
        });
    }
})();
