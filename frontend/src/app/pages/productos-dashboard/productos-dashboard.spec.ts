import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { afterEach, vi } from 'vitest';

import { ProductosDashboard } from './productos-dashboard';

describe('ProductosDashboard', () => {
  let component: ProductosDashboard;
  let fixture: ComponentFixture<ProductosDashboard>;

  beforeEach(async () => {
    vi.stubGlobal(
      'fetch',
      vi.fn().mockResolvedValue({ ok: true, json: async () => [] }),
    );

    await TestBed.configureTestingModule({
      imports: [ProductosDashboard],
      providers: [provideRouter([])],
    }).compileComponents();

    fixture = TestBed.createComponent(ProductosDashboard);
    component = fixture.componentInstance;
    await fixture.whenStable();
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('shows the product advisor and a login link without an active session', () => {
    component.sesionActiva = false;
    fixture.detectChanges();

    const element = fixture.nativeElement as HTMLElement;
    expect(element.querySelector('.agente h2')?.textContent).toContain('Asesor de productos');
    expect(element.querySelector('.inicio-sesion a')?.getAttribute('href')).toBe('/login');
  });
});
