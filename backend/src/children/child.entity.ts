import { Column, CreateDateColumn, Entity, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';

@Entity('children')
export class Child {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  name: string;

  @Column('int')
  age: number;

  @Column()
  school: string;

  @Column()
  grade: string;

  @ManyToOne(() => User, (user) => user.children, { onDelete: 'CASCADE' })
  parent: User;

  @Column()
  parentId: string;

  @CreateDateColumn({ type: 'timestamptz' })
  createdAt: Date;
}
