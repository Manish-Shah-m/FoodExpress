/*!
 * FoodExpress - Enhanced JavaScript
 * Features: Ultra-smooth Parallax, Relaxing Scroll, Professional Animations
 */

(function() {
    'use strict';

    // ========================================
    // 1. ENHANCED PARALLAX EFFECT
    // ========================================
    const heroBackground = document.querySelector('.hero-background');

    if (heroBackground) {
        const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

        if (!prefersReducedMotion) {
            function parallaxScroll() {
                const scrolled = window.pageYOffset;
                const heroSection = document.querySelector('.hero');

                if (!heroSection) return;

                const heroHeight = heroSection.offsetHeight;

                if (scrolled <= heroHeight) {
                    const parallaxSpeed = 0.5;
                    heroBackground.style.transform = `translateY(${scrolled * parallaxSpeed}px)`;
                }
            }

            let ticking = false;

            window.addEventListener('scroll', function() {
                if (!ticking) {
                    window.requestAnimationFrame(function() {
                        parallaxScroll();
                        ticking = false;
                    });
                    ticking = true;
                }
            });
        }
    }

    // ========================================
    // 2. ULTRA-SMOOTH SCROLL TO MENU
    // ========================================

    /**
     * Custom smooth scroll with easing
     * @param {number} targetPosition - Target scroll position
     * @param {number} duration - Animation duration in milliseconds
     */
    function smoothScrollTo(targetPosition, duration) {
        const startPosition = window.pageYOffset;
        const distance = targetPosition - startPosition;
        let startTime = null;

        // Easing function for smooth deceleration (ease-in-out-cubic)
        function easeInOutCubic(t) {
            return t < 0.5
                ? 4 * t * t * t
                : 1 - Math.pow(-2 * t + 2, 3) / 2;
        }

        function animation(currentTime) {
            if (startTime === null) startTime = currentTime;

            const timeElapsed = currentTime - startTime;
            const progress = Math.min(timeElapsed / duration, 1);
            const ease = easeInOutCubic(progress);

            window.scrollTo(0, startPosition + distance * ease);

            if (timeElapsed < duration) {
                requestAnimationFrame(animation);
            }
        }

        requestAnimationFrame(animation);
    }

    /**
     * Scroll to menu section with smooth animation
     */
    function scrollToMenu() {
        const menuSection = document.querySelector('.food-items');

        if (menuSection) {
            const headerHeight = document.querySelector('.navbar')?.offsetHeight || 0;
            const categoriesHeight = document.querySelector('.categories')?.offsetHeight || 0;
            const offset = headerHeight + categoriesHeight + 20;

            const elementPosition = menuSection.getBoundingClientRect().top + window.pageYOffset;
            const targetPosition = elementPosition - offset;

            // Smooth scroll with 1200ms duration for relaxing effect
            smoothScrollTo(targetPosition, 1200);
        }
    }

    /**
     * Check URL parameters and auto-scroll on page load
     */
    function checkAndScrollToMenu() {
        const urlParams = new URLSearchParams(window.location.search);
        const searchQuery = urlParams.get('search');
        const category = urlParams.get('category');

        if ((searchQuery && searchQuery.trim() !== '') || (category && category.trim() !== '')) {
            // Wait for page to fully render
            setTimeout(function() {
                scrollToMenu();
            }, 400);
        }
    }

    // Execute on page load
    window.addEventListener('load', checkAndScrollToMenu);

    // ========================================
    // 3. SCROLL INDICATOR CLICK HANDLER
    // ========================================
    const scrollIndicator = document.querySelector('.hero-scroll-indicator');

    if (scrollIndicator) {
        scrollIndicator.addEventListener('click', function() {
            scrollToMenu();
        });

        // Keyboard accessibility
        scrollIndicator.setAttribute('tabindex', '0');
        scrollIndicator.setAttribute('role', 'button');
        scrollIndicator.setAttribute('aria-label', 'Scroll to menu');

        scrollIndicator.addEventListener('keydown', function(e) {
            if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                scrollToMenu();
            }
        });
    }

    // ========================================
    // 4. CATEGORY FILTER SMOOTH SCROLL
    // ========================================
    const categoryButtons = document.querySelectorAll('.category-btn');

    categoryButtons.forEach(function(button) {
        button.addEventListener('click', function(e) {
            // Auto-scroll will happen on page load
        });
    });

    // ========================================
    // 5. FADE-IN ANIMATION FOR FOOD CARDS
    // ========================================
    function fadeInElements() {
        const foodCards = document.querySelectorAll('.food-card');

        if (!foodCards.length) return;

        const observer = new IntersectionObserver(function(entries) {
            entries.forEach(function(entry, index) {
                if (entry.isIntersecting) {
                    setTimeout(function() {
                        entry.target.style.opacity = '1';
                        entry.target.style.transform = 'translateY(0)';
                    }, index * 80); // Slower stagger for relaxed feel

                    observer.unobserve(entry.target);
                }
            });
        }, {
            threshold: 0.1,
            rootMargin: '0px 0px -80px 0px'
        });

        foodCards.forEach(function(card) {
            card.style.opacity = '0';
            card.style.transform = 'translateY(30px)';
            card.style.transition = 'opacity 0.8s cubic-bezier(0.4, 0, 0.2, 1), transform 0.8s cubic-bezier(0.4, 0, 0.2, 1)';
            observer.observe(card);
        });
    }

    if (window.IntersectionObserver) {
        fadeInElements();
    }

    // ========================================
    // 6. HIGHLIGHT SEARCHED ITEMS
    // ========================================
    function highlightSearchResults() {
        const urlParams = new URLSearchParams(window.location.search);
        const searchQuery = urlParams.get('search');

        if (searchQuery && searchQuery.trim() !== '') {
            const foodCards = document.querySelectorAll('.food-card');
            const query = searchQuery.toLowerCase();

            foodCards.forEach(function(card) {
                const name = card.querySelector('.food-name')?.textContent.toLowerCase() || '';
                const description = card.querySelector('.food-description')?.textContent.toLowerCase() || '';

                if (name.includes(query) || description.includes(query)) {
                    setTimeout(function() {
                        card.style.border = '2px solid #2563EB';
                        card.style.boxShadow = '0 4px 12px rgba(37, 99, 235, 0.15)';
                        card.style.transition = 'all 0.4s ease';

                        setTimeout(function() {
                            card.style.border = '';
                            card.style.boxShadow = '';
                        }, 3500);
                    }, 1400); // Delay to let scroll complete
                }
            });
        }
    }

    window.addEventListener('load', highlightSearchResults);

    // ========================================
    // 7. NAVBAR SCROLL EFFECT
    // ========================================
    const navbar = document.querySelector('.navbar');

    if (navbar) {
        let lastScroll = 0;

        window.addEventListener('scroll', function() {
            const currentScroll = window.pageYOffset;

            if (currentScroll > 50) {
                navbar.style.boxShadow = '0 2px 8px rgba(0, 0, 0, 0.1)';
                navbar.style.transition = 'box-shadow 0.3s ease';
            } else {
                navbar.style.boxShadow = '0 1px 3px 0 rgba(0, 0, 0, 0.05)';
            }

            lastScroll = currentScroll;
        });
    }

    // ========================================
    // 8. SMOOTH FORM VALIDATION FEEDBACK
    // ========================================
    const forms = document.querySelectorAll('form');

    forms.forEach(function(form) {
        form.addEventListener('submit', function(e) {
            const requiredFields = form.querySelectorAll('[required]');
            let isValid = true;

            requiredFields.forEach(function(field) {
                if (!field.value.trim()) {
                    isValid = false;
                    field.style.borderColor = '#DC2626';
                    field.style.transition = 'border-color 0.3s ease';

                    setTimeout(function() {
                        field.style.borderColor = '';
                    }, 2500);
                }
            });

            if (!isValid) {
                e.preventDefault();
            }
        });
    });

    // ========================================
    // 9. CART BADGE PULSE ANIMATION
    // ========================================
    const cartBadge = document.querySelector('.cart-badge');

    if (cartBadge) {
        const observer = new MutationObserver(function(mutations) {
            mutations.forEach(function(mutation) {
                if (mutation.type === 'characterData' || mutation.type === 'childList') {
                    cartBadge.style.animation = 'none';
                    setTimeout(function() {
                        cartBadge.style.animation = 'pulse 0.6s ease';
                    }, 10);
                }
            });
        });

        observer.observe(cartBadge, {
            characterData: true,
            childList: true,
            subtree: true
        });
    }

    // ========================================
    // 10. SMOOTH ANCHOR LINKS
    // ========================================
    document.querySelectorAll('a[href^="#"]').forEach(function(anchor) {
        anchor.addEventListener('click', function(e) {
            const href = this.getAttribute('href');
            if (href !== '#' && href !== '') {
                e.preventDefault();
                const target = document.querySelector(href);
                if (target) {
                    const targetPosition = target.getBoundingClientRect().top + window.pageYOffset - 80;
                    smoothScrollTo(targetPosition, 1000);
                }
            }
        });
    });

    // ========================================
    // 11. BUTTON HOVER EFFECTS
    // ========================================
    const buttons = document.querySelectorAll('.btn');

    buttons.forEach(function(button) {
        button.addEventListener('mouseenter', function() {
            this.style.transition = 'all 0.3s cubic-bezier(0.4, 0, 0.2, 1)';
        });
    });

    // ========================================
    // 12. CATEGORY BUTTONS SMOOTH TRANSITION
    // ========================================
    const categoryBtns = document.querySelectorAll('.category-btn');

    categoryBtns.forEach(function(btn) {
        btn.style.transition = 'all 0.3s cubic-bezier(0.4, 0, 0.2, 1)';
    });

    // ========================================
    // 13. CONSOLE WELCOME MESSAGE
    // ========================================
    console.log('%c🍕 FoodExpress', 'color: #2563EB; font-size: 24px; font-weight: bold;');
    console.log('%cWelcome to FoodExpress! Enjoy your meal! 🍽️', 'color: #6C757D; font-size: 14px;');

})();

// ========================================
// GLOBAL STYLES FOR ANIMATIONS
// ========================================
const style = document.createElement('style');
style.textContent = `
    @keyframes pulse {
        0%, 100% {
            transform: scale(1);
        }
        50% {
            transform: scale(1.15);
        }
    }
    
    /* Ensure smooth transitions globally */
    * {
        scroll-behavior: auto !important; /* We use custom smooth scroll */
    }
`;
document.head.appendChild(style);