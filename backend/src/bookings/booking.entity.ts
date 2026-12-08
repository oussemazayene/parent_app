import { Column, CreateDateColumn, Entity, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { Child } from '../children/child.entity';
import { Driver } from '../drivers/driver.entity';
import { User } from '../users/user.entity';

export enum BookingStatus {
  Pending = 'Pending',
  Confirmed = 'Confirmed',
  Completed = 'Completed',
  Cancelled = 'Cancelled',
}

@Entity('bookings')
export class Booking {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  parent: User;

  @Column()
  parentId: string;

  @ManyToOne(() => Driver, { eager: true, onDelete: 'CASCADE' })
  driver: Driver;

  @Column()
  driverId: string;

  @ManyToOne(() => Child, { eager: true, onDelete: 'SET NULL', nullable: true })
  child: Child | null;

  @Column({ nullable: true })
  childId: string | null;

  @Column()
  pickupAddress: string;

  @Column()
  destination: string;

  @Column('double precision')
  pickupLat: number;

  @Column('double precision')
  pickupLng: number;

  @Column('double precision', { nullable: true })
  destinationLat: number | null;

  @Column('double precision', { nullable: true })
  destinationLng: number | null;

  /** Trip date, "YYYY-MM-DD". */
  @Column('date')
  date: string;

  /** Pickup time, "HH:mm". */
  @Column()
  time: string;

  @Column({ default: '' })
  notes: string;

  @Column({ type: 'enum', enum: BookingStatus, default: BookingStatus.Pending })
  status: BookingStatus;

  @CreateDateColumn({ type: 'timestamptz' })
  createdAt: Date;
}
