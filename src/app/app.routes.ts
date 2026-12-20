import { Routes } from '@angular/router';
export const routes: Routes = [
  { path: '', loadComponent: () => import('./pages/home.page').then(m => m.HomePage) },
  { path: 'services', loadComponent: () => import('./pages/services.page').then(m => m.ServicesPage) },
  { path: 'services/:id', loadComponent: () => import('./pages/service-detail.page').then(m => m.ServiceDetailPage) },
  { path: 'login', loadComponent: () => import('./pages/account.page').then(m => m.LoginPage) },
  { path: 'register', loadComponent: () => import('./pages/account.page').then(m => m.RegisterPage) },
  { path: 'dashboard', loadComponent: () => import('./pages/dashboard.page').then(m => m.DashboardPage) },
  { path: 'dashboard/services', loadComponent: () => import('./pages/dashboard.page').then(m => m.ManageServicesPage) },
  { path: 'dashboard/services/new', loadComponent: () => import('./pages/dashboard.page').then(m => m.CreateServicePage) },
  { path: '**', redirectTo: '' },
];
