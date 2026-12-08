import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { UpdateUserDto } from './dto/update-user.dto';
import { User } from './user.entity';

@Injectable()
export class UsersService {
  constructor(@InjectRepository(User) private readonly repo: Repository<User>) {}

  findByEmail(email: string, withPassword = false) {
    return withPassword
      ? this.repo.createQueryBuilder('u').addSelect('u.passwordHash').where('u.email = :email', { email }).getOne()
      : this.repo.findOneBy({ email });
  }

  create(data: Partial<User>) {
    return this.repo.save(this.repo.create(data));
  }

  async findById(id: string) {
    const user = await this.repo.findOneBy({ id });
    if (!user) throw new NotFoundException('User not found');
    return user;
  }

  async update(id: string, dto: UpdateUserDto) {
    const user = await this.findById(id);
    if (dto.email) {
      dto.email = dto.email.trim().toLowerCase();
      const other = await this.repo.findOneBy({ email: dto.email });
      if (other && other.id !== id) throw new ConflictException('Email already in use');
    }
    Object.assign(user, dto);
    return this.repo.save(user);
  }
}
