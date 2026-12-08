import { Column, Entity, OneToMany, PrimaryGeneratedColumn, UpdateDateColumn } from 'typeorm';
import { numeric } from '../common/numeric.transformer';
import { Review } from './review.entity';

@Entity('drivers')
export class Driver {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  name: string;

  @Column()
  car: string;

  @Column()
  city: string;

  @Column()
  phone: string;

  /** Price of one trip, in Tunisian dinars. */
  @Column('numeric', { precision: 8, scale: 2, transformer: numeric })
  pricePerTrip: number;

  /** Average of all reviews, kept up to date when a review is added. */
  @Column('numeric', { precision: 2, scale: 1, default: 0, transformer: numeric })
  rating: number;

  @Column('int', { default: 0 })
  reviewsCount: number;

  /** Working hours, "HH:mm". */
  @Column({ default: '07:00' })
  availableFrom: string;

  @Column({ default: '17:00' })
  availableTo: string;

  @Column({ default: true })
  isOnline: boolean;

  /** Last known GPS position of the driver. */
  @Column('double precision')
  latitude: number;

  @Column('double precision')
  longitude: number;

  @UpdateDateColumn({ type: 'timestamptz' })
  locationUpdatedAt: Date;

  @OneToMany(() => Review, (review) => review.driver)
  reviews: Review[];
}
