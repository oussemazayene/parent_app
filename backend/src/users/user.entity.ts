import { Column, CreateDateColumn, Entity, OneToMany, PrimaryGeneratedColumn } from 'typeorm';
import { Child } from '../children/child.entity';

@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  fullName: string;

  @Column({ unique: true })
  email: string;

  @Column({ default: '' })
  phone: string;

  @Column({ default: '' })
  address: string;

  @Column({ default: '' })
  city: string;

  @Column({ select: false })
  passwordHash: string;

  @OneToMany(() => Child, (child) => child.parent)
  children: Child[];

  @CreateDateColumn({ type: 'timestamptz' })
  createdAt: Date;
}
