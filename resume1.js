// Visitor Counter Implementation
(function() {
    'use strict';

    // Initialize visitor count
    function initVisitorCounter() {
        const visitorCountElement = document.getElementById('visitorCount');
        
        if (!visitorCountElement) {
            console.error('Visitor count element not found');
            return;
        }

        // Get current count from localStorage
        let visitorCount = localStorage.getItem('visitorCount');
        
        // Check if this is a new visit (using sessionStorage)
        const hasVisitedThisSession = sessionStorage.getItem('hasVisited');
        
        if (!visitorCount) {
            // First time visitor
            visitorCount = 1;
        } else {
            visitorCount = parseInt(visitorCount, 10);
            
            // Only increment if this is a new session
            if (!hasVisitedThisSession) {
                visitorCount++;
            }
        }
        
        // Save the updated count
        localStorage.setItem('visitorCount', visitorCount);
        
        // Mark this session as visited
        sessionStorage.setItem('hasVisited', 'true');
        
        // Display the count with animation
        animateCounter(visitorCountElement, visitorCount);
    }

    // Animate counter from 0 to target value
    function animateCounter(element, targetValue) {
        let currentValue = 0;
        const duration = 1000; // 1 second
        const increment = targetValue / (duration / 16); // ~60fps
        
        const timer = setInterval(() => {
            currentValue += increment;
            
            if (currentValue >= targetValue) {
                currentValue = targetValue;
                clearInterval(timer);
            }
            
            element.textContent = Math.floor(currentValue);
        }, 16);
    }

    // Smooth scroll for navigation links
    function initSmoothScroll() {
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function(e) {
                const href = this.getAttribute('href');
                
                // Skip if it's just '#'
                if (href === '#') return;
                
                e.preventDefault();
                
                const targetId = href.substring(1);
                const targetElement = document.getElementById(targetId);
                
                if (targetElement) {
                    const navHeight = document.querySelector('.nav')?.offsetHeight || 0;
                    const targetPosition = targetElement.offsetTop - navHeight;
                    
                    window.scrollTo({
                        top: targetPosition,
                        behavior: 'smooth'
                    });
                }
            });
        });
    }

    // Highlight active navigation item on scroll
    function initActiveNavHighlight() {
        const sections = document.querySelectorAll('.section, .hero');
        const navLinks = document.querySelectorAll('.nav-links a');
        
        function highlightNavigation() {
            let current = '';
            const navHeight = document.querySelector('.nav')?.offsetHeight || 0;
            
            sections.forEach(section => {
                const sectionTop = section.offsetTop - navHeight - 100;
                const sectionHeight = section.offsetHeight;
                
                if (window.scrollY >= sectionTop && window.scrollY < sectionTop + sectionHeight) {
                    current = section.getAttribute('id');
                }
            });
            
            navLinks.forEach(link => {
                link.style.color = '';
                const href = link.getAttribute('href');
                if (href === `#${current}`) {
                    link.style.color = '#667eea';
                }
            });
        }
        
        window.addEventListener('scroll', highlightNavigation);
        highlightNavigation(); // Initial call
    }

    // Add scroll reveal animation for sections
    function initScrollReveal() {
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };
        
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.style.opacity = '1';
                    entry.target.style.transform = 'translateY(0)';
                }
            });
        }, observerOptions);
        
        // Observe all cards and timeline items
        const elements = document.querySelectorAll(
            '.card, .cert-card, .skill-category, .timeline-item, .publication-item, .contact-link'
        );
        
        elements.forEach(el => {
            el.style.opacity = '0';
            el.style.transform = 'translateY(20px)';
            el.style.transition = 'opacity 0.6s ease, transform 0.6s ease';
            observer.observe(el);
        });
    }

    // Initialize all functionality when DOM is ready
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }

    function init() {
        initVisitorCounter();
        initSmoothScroll();
        initActiveNavHighlight();
        initScrollReveal();
        
        console.log('Resume website initialized successfully!');
    }
})();