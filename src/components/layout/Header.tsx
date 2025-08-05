
import React, { useState, useEffect } from "react";
import { Link, useLocation } from "react-router-dom";
import { Menu, X, Play } from "lucide-react";
import { Button } from "@/components/ui/button";
import { useAuthContext } from "@/contexts/AuthContext";
import UserProfileButton from "@/components/auth/UserProfileButton";
import SmartNotificationCenter from "@/components/notifications/SmartNotificationCenter";
import { navLinks, useFilteredNavLinks } from "./header/NavLinks";
import { useProStatus } from "@/hooks/useProStatus";
import { useOnboarding } from "@/components/onboarding/OnboardingProvider";

export default function Header() {
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const [mounted, setMounted] = useState(false);
  const { isPro } = useProStatus();
  const { startOnboarding, isCompleted } = useOnboarding();
  
  let location = null;
  let isAuthenticated = false;
  
  try {
    location = useLocation();
    const authContext = useAuthContext();
    isAuthenticated = authContext?.isAuthenticated || false;
  } catch (error) {
    console.log('Router context not ready yet');
  }

  useEffect(() => {
    setMounted(true);
  }, []);

  const filteredNavLinks = useFilteredNavLinks(isAuthenticated, isPro);

  const handleStartTour = () => {
    // Resetar estado para permitir refazer o tour
    localStorage.removeItem('azuria-onboarding-completed');
    startOnboarding();
  };

  if (!mounted) {
    return (
      <header className="sticky top-0 z-40 w-full border-b bg-white/95 backdrop-blur supports-[backdrop-filter]:bg-white/60">
        <div className="container flex h-16 items-center justify-between">
          <div className="flex items-center space-x-4">
            <Link to="/" className="flex items-center space-x-2">
              <span className="text-xl font-bold text-brand-600">Azuria</span>
            </Link>
          </div>
          <div className="animate-pulse h-8 w-24 bg-gray-200 rounded" />
        </div>
      </header>
    );
  }

  const isActivePath = (path: string) => {
    if (!location) return false;
    return location.pathname === path;
  };

  return (
    <header className="sticky top-0 z-40 w-full border-b bg-white/95 backdrop-blur supports-[backdrop-filter]:bg-white/60">
      <div className="container flex h-16 items-center justify-between">
        <div className="flex items-center space-x-4">
          <Link to="/" className="flex items-center space-x-2">
            <span className="text-xl font-bold text-brand-600">Azuria</span>
          </Link>
        </div>

        {/* Desktop Navigation */}
        <nav className="hidden md:flex items-center space-x-1">
          {filteredNavLinks.slice(0, 6).map((link) => (
            <Link
              key={link.to}
              to={link.to}
              data-onboarding={link.dataOnboarding}
              className={`px-3 py-2 rounded-md text-sm font-medium transition-colors relative ${
                isActivePath(link.path)
                  ? "bg-brand-100 text-brand-900"
                  : "text-gray-600 hover:text-brand-600 hover:bg-gray-100"
              }`}
            >
              <div className="flex items-center gap-2">
                {link.icon}
                <span>{link.label}</span>
              </div>
              {link.badge && (
                <span className={`absolute -top-1 -right-1 px-1.5 py-0.5 text-xs font-medium rounded-full ${
                  link.badge === 'Novo' ? 'bg-green-500 text-white' : 'bg-purple-500 text-white'
                }`}>
                  {link.badge}
                </span>
              )}
            </Link>
          ))}
        </nav>

        {/* Right side items */}
        <div className="flex items-center space-x-3">
          {/* Botão Tour - sempre visível quando autenticado */}
          {isAuthenticated && (
            <Button
              variant="ghost"
              size="sm"
              onClick={handleStartTour}
              className="hidden md:flex items-center gap-2 text-brand-600 hover:text-brand-700 hover:bg-brand-50"
            >
              <Play className="h-4 w-4" />
              Fazer Tour
            </Button>
          )}
          
          {/* Notificações (apenas para usuários logados) */}
          {isAuthenticated && <SmartNotificationCenter />}
          
          {/* User Profile or Auth buttons */}
          {isAuthenticated ? (
            <UserProfileButton />
          ) : (
            <div className="hidden md:flex items-center space-x-2">
              <Link to="/login">
                <Button variant="ghost" size="sm">
                  Entrar
                </Button>
              </Link>
              <Link to="/cadastro">
                <Button size="sm" className="bg-brand-600 hover:bg-brand-700">
                  Cadastro Grátis
                </Button>
              </Link>
            </div>
          )}

          {/* Mobile menu button */}
          <Button
            variant="ghost"
            size="sm"
            className="md:hidden"
            onClick={() => setIsMenuOpen(!isMenuOpen)}
          >
            {isMenuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
          </Button>
        </div>
      </div>

      {/* Mobile Navigation */}
      {isMenuOpen && (
        <div className="md:hidden border-t bg-white">
          <div className="container py-4 space-y-2">
            {isAuthenticated && (
              <Button
                variant="ghost"
                size="sm"
                onClick={() => {
                  handleStartTour();
                  setIsMenuOpen(false);
                }}
                className="w-full justify-start text-brand-600 hover:text-brand-700 hover:bg-brand-50"
              >
                <Play className="h-4 w-4 mr-2" />
                Fazer Tour
              </Button>
            )}
            
            {filteredNavLinks.map((link) => (
              <Link
                key={link.to}
                to={link.to}
                className={`flex items-center gap-3 px-3 py-2 rounded-md text-sm font-medium transition-colors ${
                  isActivePath(link.path)
                    ? "bg-brand-100 text-brand-900"
                    : "text-gray-600 hover:text-brand-600 hover:bg-gray-100"
                }`}
                onClick={() => setIsMenuOpen(false)}
              >
                {link.icon}
                <span>{link.label}</span>
                {link.badge && (
                  <span className={`ml-auto px-2 py-1 text-xs font-medium rounded-full ${
                    link.badge === 'Novo' ? 'bg-green-500 text-white' : 'bg-purple-500 text-white'
                  }`}>
                    {link.badge}
                  </span>
                )}
              </Link>
            ))}
            
            {!isAuthenticated && (
              <div className="pt-4 border-t space-y-2">
                <Link to="/login" onClick={() => setIsMenuOpen(false)}>
                  <Button variant="ghost" size="sm" className="w-full justify-start">
                    Entrar
                  </Button>
                </Link>
                <Link to="/cadastro" onClick={() => setIsMenuOpen(false)}>
                  <Button size="sm" className="w-full bg-brand-600 hover:bg-brand-700">
                    Cadastro Grátis
                  </Button>
                </Link>
              </div>
            )}
          </div>
        </div>
      )}
    </header>
  );
}
