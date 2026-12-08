import { ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { User } from '../users/user.entity';
import { UsersService } from '../users/users.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly users: UsersService,
    private readonly jwt: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    const email = dto.email.trim().toLowerCase();
    if (await this.users.findByEmail(email)) {
      throw new ConflictException('An account with this email already exists');
    }
    const user = await this.users.create({
      fullName: dto.fullName.trim(),
      email,
      phone: dto.phone ?? '',
      address: dto.address ?? '',
      city: dto.city ?? '',
      passwordHash: await bcrypt.hash(dto.password, 10),
    });
    return this.buildResponse(user);
  }

  async login(dto: LoginDto) {
    const user = await this.users.findByEmail(dto.email.trim().toLowerCase(), true);
    if (!user || !(await bcrypt.compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('Invalid email or password');
    }
    return this.buildResponse(user);
  }

  private buildResponse(user: User) {
    const { passwordHash: _hidden, ...publicUser } = user;
    return {
      accessToken: this.jwt.sign({ sub: user.id, email: user.email }),
      user: publicUser,
    };
  }
}
