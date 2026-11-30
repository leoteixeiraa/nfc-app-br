import { DatePipe } from '@angular/common';
import { Component, HostListener, computed, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { AuthSessionStore } from '../../core/auth/auth-session.store';
import { LOCAL_TAGS_STORAGE_KEY, LocalTagsService } from '../../core/tags/local-tags.service';
import { TagAccountSyncService } from '../../core/tags/tag-account-sync.service';
import { NfcTag, tagTypeLabel } from '../../core/tags/nfc-tag';
import { ButtonComponent } from '../../shared/components/ui/button/button.component';
import { TABLE_IMPORTS } from '../../shared/components/ui/table';
import { BarChartOneComponent } from '../charts/components/bar/bar-chart-one/bar-chart-one.component';
import { dashboardData } from './dashboard-data';

@Component({
  selector: 'app-dashboard',
  imports: [DatePipe, RouterLink, ButtonComponent, ...TABLE_IMPORTS, BarChartOneComponent],
  host: { class: 'block' },
  templateUrl: './dashboard.component.html',
})
export class DashboardComponent {
  private readonly tagsService = inject(LocalTagsService);
  readonly session = inject(AuthSessionStore);
  readonly tagSync = inject(TagAccountSyncService);
  readonly loading = signal(true);
  readonly error = signal('');
  readonly tags = signal<NfcTag[]>([]);
  readonly chartMonths = signal<6 | 12>(12);
  readonly now = signal(new Date());
  readonly data = computed(() => dashboardData(this.tags(), this.chartMonths(), this.now()));
  readonly isExample = computed(() => this.tags().length === 0);
  readonly exampleCounts = [1, 2, 1, 2, 1, 3, 2, 3, 2, 3, 2, 4];
  readonly tagsChart = computed(() => ({
    categories: this.data().categories,
    values: this.isExample() ? this.exampleCounts.slice(-this.chartMonths()) : this.data().tagsByMonth,
  }));
  readonly typeLabel = tagTypeLabel;
  readonly hasValue = (value: number): boolean => value > 0;

  constructor() {
    queueMicrotask(() => this.reload());
  }

  @HostListener('window:storage', ['$event'])
  onStorage(event: StorageEvent): void {
    if (event.key === null || event.key === LOCAL_TAGS_STORAGE_KEY) {
      this.reload();
    }
  }

  reload(): void {
    this.loading.set(true);
    try {
      this.tags.set(this.tagsService.list());
      this.now.set(new Date());
      this.error.set('');
    } catch (error) {
      this.error.set(error instanceof Error ? error.message : 'Não foi possível carregar os dados deste navegador.');
    } finally {
      this.loading.set(false);
    }
  }
}
