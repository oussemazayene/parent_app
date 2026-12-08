import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Child } from './child.entity';
import { CreateChildDto, UpdateChildDto } from './dto/child.dto';

@Injectable()
export class ChildrenService {
  constructor(@InjectRepository(Child) private readonly repo: Repository<Child>) {}

  findAll(parentId: string) {
    return this.repo.find({ where: { parentId }, order: { createdAt: 'ASC' } });
  }

  /** Only returns children that belong to the given parent. */
  async findOne(parentId: string, id: string) {
    const child = await this.repo.findOneBy({ id, parentId });
    if (!child) throw new NotFoundException('Child not found');
    return child;
  }

  create(parentId: string, dto: CreateChildDto) {
    return this.repo.save(this.repo.create({ ...dto, parentId }));
  }

  async update(parentId: string, id: string, dto: UpdateChildDto) {
    const child = await this.findOne(parentId, id);
    Object.assign(child, dto);
    return this.repo.save(child);
  }

  async remove(parentId: string, id: string) {
    const child = await this.findOne(parentId, id);
    await this.repo.remove(child);
  }
}
