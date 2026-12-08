import { ValueTransformer } from 'typeorm';

/** Postgres returns NUMERIC/DECIMAL columns as strings; convert them to JS numbers. */
export const numeric: ValueTransformer = {
  to: (value?: number | null) => value,
  from: (value?: string | null) => (value === null || value === undefined ? value : parseFloat(value)),
};
