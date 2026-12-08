import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { UsersService } from '../users/users.service';
import { Driver } from './driver.entity';
import { CreateReviewDto, SearchDriversDto, UpdateLocationDto } from './dto/driver.dto';
import { Review } from './review.entity';

@Injectable()
export class DriversService {
  constructor(
    @InjectRepository(Driver) private readonly drivers: Repository<Driver>,
    @InjectRepository(Review) private readonly reviews: Repository<Review>,
    private readonly users: UsersService,
  ) {}

  search(filters: SearchDriversDto) {
    const qb = this.drivers.createQueryBuilder('d').orderBy('d.rating', 'DESC').addOrderBy('d.name', 'ASC');
    if (filters.city) qb.andWhere('d.city ILIKE :city', { city: filters.city.trim() });
    if (filters.q) qb.andWhere('(d.name ILIKE :q OR d.car ILIKE :q)', { q: `%${filters.q.trim()}%` });
    // "HH:mm" strings compare correctly as text.
    if (filters.time) qb.andWhere('d.availableFrom <= :t AND d.availableTo >= :t', { t: filters.time });
    return qb.getMany();
  }

  async findOne(id: string) {
    const driver = await this.drivers.findOneBy({ id });
    if (!driver) throw new NotFoundException('Driver not found');
    return driver;
  }

  async listReviews(driverId: string) {
    await this.findOne(driverId);
    return this.reviews.find({ where: { driverId }, order: { createdAt: 'DESC' } });
  }

  async addReview(driverId: string, userId: string, dto: CreateReviewDto) {
    const driver = await this.findOne(driverId);
    const author = await this.users.findById(userId);
    const review = await this.reviews.save(
      this.reviews.create({
        driverId,
        authorId: author.id,
        authorName: author.fullName.split(' ')[0],
        rating: dto.rating,
        comment: dto.comment ?? '',
      }),
    );
    await this.refreshRating(driver);
    return review;
  }

  async updateLocation(id: string, dto: UpdateLocationDto) {
    const driver = await this.findOne(id);
    driver.latitude = dto.latitude;
    driver.longitude = dto.longitude;
    return this.drivers.save(driver);
  }

  /** Recomputes the average rating stored on the driver. */
  private async refreshRating(driver: Driver) {
    const { avg, count } = await this.reviews
      .createQueryBuilder('r')
      .select('AVG(r.rating)', 'avg')
      .addSelect('COUNT(*)', 'count')
      .where('r.driverId = :id', { id: driver.id })
      .getRawOne();
    driver.rating = Math.round(parseFloat(avg ?? '0') * 10) / 10;
    driver.reviewsCount = parseInt(count, 10);
    await this.drivers.save(driver);
  }
}
