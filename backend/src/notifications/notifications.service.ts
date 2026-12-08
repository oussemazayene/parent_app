import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Notification, NotificationType } from './notification.entity';

@Injectable()
export class NotificationsService {
  constructor(@InjectRepository(Notification) private readonly repo: Repository<Notification>) {}

  findAll(userId: string) {
    return this.repo.find({ where: { userId }, order: { createdAt: 'DESC' }, take: 50 });
  }

  notify(userId: string, type: NotificationType, title: string, message: string) {
    return this.repo.save(this.repo.create({ userId, type, title, message }));
  }

  async markRead(userId: string, id: string) {
    const n = await this.repo.findOneBy({ id, userId });
    if (!n) throw new NotFoundException('Notification not found');
    n.read = true;
    return this.repo.save(n);
  }

  async markAllRead(userId: string) {
    await this.repo.update({ userId, read: false }, { read: true });
  }
}
