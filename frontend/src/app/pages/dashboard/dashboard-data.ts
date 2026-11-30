import { NfcTag } from '../../core/tags/nfc-tag';

export interface DashboardData {
  tagCount: number;
  activeCount: number;
  recentTags: NfcTag[];
  categories: string[];
  tagsByMonth: number[];
}

export function dashboardData(
  tags: NfcTag[],
  chartMonths: 6 | 12,
  now: Date,
): DashboardData {
  const months = Array.from({ length: chartMonths }, (_, index) =>
    new Date(now.getFullYear(), now.getMonth() - chartMonths + 1 + index, 1));
  
  const byMonth = months.map((month) =>
    tags.filter((tag) => {
      const created = new Date(tag.createdAt);
      return created.getFullYear() === month.getFullYear() && created.getMonth() === month.getMonth();
    }));

  return {
    tagCount: tags.length,
    activeCount: tags.filter((tag) => tag.active !== false).length,
    recentTags: [...tags].sort((a, b) => Date.parse(b.createdAt) - Date.parse(a.createdAt)).slice(0, 5),
    categories: months.map((month) => new Intl.DateTimeFormat('pt-BR', { month: 'short', year: '2-digit' }).format(month)),
    tagsByMonth: byMonth.map((items) => items.length),
  };
}
