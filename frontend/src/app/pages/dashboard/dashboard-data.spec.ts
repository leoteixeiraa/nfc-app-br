import { NfcTag } from '../../core/tags/nfc-tag';
import { dashboardData } from './dashboard-data';

describe('dashboardData', () => {
  const now = new Date(2026, 10, 15, 12);
  const makeTag = (id: string, date: Date, active?: boolean): NfcTag => ({
    id, name: id, type: 'url', destinationUrl: 'https://example.com',
    createdAt: date.toISOString(), updatedAt: date.toISOString(), active,
  });
  const tags = [
    makeTag('novembro', new Date(2026, 10, 3), true),
    makeTag('outubro', new Date(2026, 9, 20), false),
    makeTag('maio', new Date(2026, 4, 1)),
    makeTag('antiga', new Date(2025, 1, 1)),
  ];

  it('calcula os indicadores de placas', () => {
    const data = dashboardData(tags, 12, now);
    expect(data.tagCount).toBe(4);
    expect(data.activeCount).toBe(3);
    expect(dashboardData([], 12, now).tagCount).toBe(0);
  });

  it('limita a cinco placas recentes', () => {
    const many = Array.from({ length: 8 }, (_, index) => makeTag(String(index), new Date(2026, 10, index + 1)));
    const data = dashboardData([...many, makeTag('futura', new Date(2026, 11, 1))], 12, now);
    expect(data.tagCount).toBe(9);
    expect(data.recentTags.map((tag) => tag.id)).toEqual(['futura', '7', '6', '5', '4']);
  });

  it('calcula placas por mês e gera categorias corretamente', () => {
    const data = dashboardData(tags, 6, now);
    expect(data.tagsByMonth.reduce((sum, value) => sum + value, 0)).toBe(2);
    expect(data.categories.length).toBe(6);
  });
});
