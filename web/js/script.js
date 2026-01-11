/**
 * FoodExpress - Professional JavaScript
 * Author: FoodExpress Team
 * Description: Clean, production-ready JavaScript for user interactions
 */

(function() {
    'use strict';

    // ==================== DOM READY ====================
    document.addEventListener('DOMContentLoaded', function() {
        initializeApp();
    });

    /**
     * Initialize all app functionalities
     */
    function initializeApp() {
        initQuantityInputs();
        initFormValidation();
        initModalHandlers();
        initAutoHideAlerts();
        preventFormResubmission();
    }

    // ==================== QUANTITY INPUT HANDLING ====================
    /**
     * Ensure quantity inputs stay within valid range
     */
    function initQuantityInputs() {
        const quantityInputs = document.querySelectorAll('.quantity-input');

        quantityInputs.forEach(function(input) {
            input.addEventListener('input', function() {
                let value = parseInt(this.value);

                if (isNaN(value) || value < 1) {
                    this.value = 1;
                } else if (value > 10) {
                    this.value = 10;
                }
            });

            // Prevent non-numeric input
            input.addEventListener('keypress', function(e) {
                if (e.key && !/[0-9]/.test(e.key)) {
                    e.preventDefault();
                }
            });
        });
    }

    // ==================== FORM VALIDATION ====================
    /**
     * Basic client-side form validation
     */
    function initFormValidation() {
        const forms = document.querySelectorAll('form');

        forms.forEach(function(form) {
            form.addEventListener('submit', function(e) {
                const requiredInputs = form.querySelectorAll('[required]');
                let isValid = true;

                requiredInputs.forEach(function(input) {
                    if (!input.value.trim()) {
                        isValid = false;
                        input.style.borderColor = '#DC3545';

                        setTimeout(function() {
                            input.style.borderColor = '';
                        }, 2000);
                    }
                });

                if (!isValid) {
                    e.preventDefault();
                    showNotification('Please fill in all required fields', 'error');
                }
            });
        });
    }

    // ==================== TAB SWITCHING ====================
    /**
     * Switch between tabs in admin dashboard
     * @param {string} tabName - ID of tab to show
     * @param {HTMLElement} button - Button element clicked
     */
    window.showTab = function(tabName, button) {
        // Hide all tab contents
        const tabContents = document.querySelectorAll('.tab-content');
        tabContents.forEach(function(content) {
            content.classList.remove('active');
            content.setAttribute('aria-hidden', 'true');
        });

        // Remove active class from all buttons
        const tabButtons = document.querySelectorAll('.tab-button');
        tabButtons.forEach(function(btn) {
            btn.classList.remove('active');
            btn.setAttribute('aria-selected', 'false');
        });

        // Show selected tab
        const selectedTab = document.getElementById(tabName);
        if (selectedTab) {
            selectedTab.classList.add('active');
            selectedTab.setAttribute('aria-hidden', 'false');
        }

        // Activate clicked button
        if (button) {
            button.classList.add('active');
            button.setAttribute('aria-selected', 'true');
        }
    };

    // ==================== MODAL HANDLERS ====================
    /**
     * Initialize modal open/close functionality
     */
    function initModalHandlers() {
        const modal = document.getElementById('editModal');

        if (modal) {
            // Close on outside click
            window.addEventListener('click', function(event) {
                if (event.target === modal) {
                    closeEditModal();
                }
            });

            // Close on Escape key
            window.addEventListener('keydown', function(event) {
                if (event.key === 'Escape' && modal.style.display === 'block') {
                    closeEditModal();
                }
            });
        }
    }

    /**
     * Open edit modal with food item data
     */
    window.editItem = function(itemId, name, description, price, category, image) {
        document.getElementById('editItemId').value = itemId;
        document.getElementById('editName').value = name;
        document.getElementById('editDescription').value = description;
        document.getElementById('editPrice').value = price;
        document.getElementById('editCategory').value = category;
        document.getElementById('editCurrentImage').value = image;

        const modal = document.getElementById('editModal');
        if (modal) {
            modal.style.display = 'block';
            document.body.style.overflow = 'hidden';

            // Focus first input
            setTimeout(function() {
                document.getElementById('editName').focus();
            }, 100);
        }
    };

    /**
     * Close edit modal
     */
    window.closeEditModal = function() {
        const modal = document.getElementById('editModal');
        if (modal) {
            modal.style.display = 'none';
            document.body.style.overflow = '';
        }
    };

    // ==================== NOTIFICATIONS ====================
    /**
     * Show notification message
     * @param {string} message - Message to display
     * @param {string} type - 'success' or 'error'
     */
    function showNotification(message, type) {
        const notification = document.createElement('div');
        notification.className = 'notification notification-' + type;
        notification.textContent = message;
        notification.setAttribute('role', 'alert');

        notification.style.cssText = `
            position: fixed;
            top: 100px;
            right: 24px;
            max-width: 400px;
            padding: 16px 20px;
            background: ${type === 'error' ? '#DC3545' : '#28A745'};
            color: white;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
            z-index: 10000;
            font-weight: 500;
            animation: slideInRight 0.3s ease-out;
        `;

        document.body.appendChild(notification);

        setTimeout(function() {
            notification.style.animation = 'slideOutRight 0.3s ease-in';
            setTimeout(function() {
                notification.remove();
            }, 300);
        }, 3000);
    }

    // ==================== AUTO-HIDE ALERTS ====================
    /**
     * Automatically hide success/error alerts after 5 seconds
     */
    function initAutoHideAlerts() {
        const alerts = document.querySelectorAll('.alert');

        alerts.forEach(function(alert) {
            setTimeout(function() {
                alert.style.transition = 'opacity 0.3s ease-out, transform 0.3s ease-out';
                alert.style.opacity = '0';
                alert.style.transform = 'translateY(-10px)';

                setTimeout(function() {
                    alert.remove();
                }, 300);
            }, 5000);
        });
    }

    // ==================== PREVENT FORM RESUBMISSION ====================
    /**
     * Prevent form resubmission on page reload
     */
    function preventFormResubmission() {
        if (window.history.replaceState) {
            window.history.replaceState(null, null, window.location.href);
        }
    }

    // ==================== IMAGE LAZY LOADING ====================
    /**
     * Implement lazy loading for images
     */
    if ('IntersectionObserver' in window) {
        const imageObserver = new IntersectionObserver(function(entries, observer) {
            entries.forEach(function(entry) {
                if (entry.isIntersecting) {
                    const img = entry.target;
                    if (img.dataset.src) {
                        img.src = img.dataset.src;
                        img.removeAttribute('data-src');
                    }
                    observer.unobserve(img);
                }
            });
        });

        // Observe all images with data-src attribute
        document.querySelectorAll('img[data-src]').forEach(function(img) {
            imageObserver.observe(img);
        });
    }

    // ==================== SMOOTH SCROLL ====================
    /**
     * Smooth scroll for anchor links
     */
    document.querySelectorAll('a[href^="#"]').forEach(function(anchor) {
        anchor.addEventListener('click', function(e) {
            const href = this.getAttribute('href');
            if (href !== '#' && href !== '#!') {
                const target = document.querySelector(href);
                if (target) {
                    e.preventDefault();
                    target.scrollIntoView({
                        behavior: 'smooth',
                        block: 'start'
                    });
                }
            }
        });
    });

    // ==================== ACCESSIBILITY ENHANCEMENTS ====================
    /**
     * Ensure keyboard navigation works properly
     */
    document.addEventListener('keydown', function(e) {
        // Tab trap in modal
        const modal = document.getElementById('editModal');
        if (modal && modal.style.display === 'block' && e.key === 'Tab') {
            const focusableElements = modal.querySelectorAll(
                'button, input, select, textarea, [tabindex]:not([tabindex="-1"])'
            );

            const firstElement = focusableElements[0];
            const lastElement = focusableElements[focusableElements.length - 1];

            if (e.shiftKey && document.activeElement === firstElement) {
                e.preventDefault();
                lastElement.focus();
            } else if (!e.shiftKey && document.activeElement === lastElement) {
                e.preventDefault();
                firstElement.focus();
            }
        }
    });

    // ==================== CSS ANIMATIONS ====================
    const style = document.createElement('style');
    style.textContent = `
        @keyframes slideInRight {
            from {
                transform: translateX(100%);
                opacity: 0;
            }
            to {
                transform: translateX(0);
                opacity: 1;
            }
        }
        
        @keyframes slideOutRight {
            from {
                transform: translateX(0);
                opacity: 1;
            }
            to {
                transform: translateX(100%);
                opacity: 0;
            }
        }
    `;
    document.head.appendChild(style);

})();