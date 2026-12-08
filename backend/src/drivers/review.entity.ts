import { Column, CreateDateColumn, Entity, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';
import { Driver } from './driver.entity';

@Entity('reviews')
export class Review {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column('int')
  rating: number;

  @Column({ default: '' })
  comment: string;

  @ManyToOne(() => Driver, (driver) => driver.reviews, { onDelete: 'CASCADE' })
  driver: Driver;

  @Column()
  driverId: string;

  @ManyToOne(() => User, { onDelete: 'SET NULL', nullable: true })
  author: User | null;

  @Column({ nullable: true })
  authorId: string | null;

  /** Name displayed with the review (kept even if the account is deleted). */
  @Column()
  authorName: string;

  @CreateDateColumn({ type: 'timestamptz' })
  createdAt: Date;
}
