
import React from 'react';
import { Helmet } from 'react-helmet-async';
import Layout from '@/components/layout/Layout';
import PersonalizedDashboard from '@/components/dashboard/PersonalizedDashboard';

export default function DashboardPage() {
  return (
    <>
      <Helmet>
        <title>Dashboard Personalizado - Precifica+</title>
        <meta name="description" content="Dashboard personalizado com widgets arrastar e soltar, métricas personalizáveis e múltiplos dashboards." />
      </Helmet>
      
      <Layout>
        <div className="container mx-auto py-8 px-4">
          <PersonalizedDashboard />
        </div>
      </Layout>
    </>
  );
}
