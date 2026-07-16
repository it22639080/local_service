import {
  BadRequestException,
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import type { User, UserRole } from '@prisma/client';
import * as bcrypt from 'bcrypt';
import { randomBytes } from 'crypto';
import type { SignOptions } from 'jsonwebtoken';
import { PrismaService } from '../../prisma/prisma.service';
import { UsersService } from '../users/users.service';
import { SafeUser } from '../users/types/safe-user.type';
import { ForgotPasswordDto } from './dto/forgot-password.dto';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { RegisterDto } from './dto/register.dto';
import { ResetPasswordDto } from './dto/reset-password.dto';
import { AuthTokens } from './types/tokens.type';

@Injectable()
export class AuthService {
  private readonly passwordSaltRounds = 12;
  private readonly tokenSaltRounds = 12;

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    private readonly usersService: UsersService,
  ) {}

  async register(dto: RegisterDto) {
    await this.assertUniqueEmailAndPhone(dto.email, dto.phone);

    const passwordHash = await bcrypt.hash(
      dto.password,
      this.passwordSaltRounds,
    );
    const user = await this.prisma.user.create({
      data: {
        fullName: dto.fullName,
        email: dto.email.toLowerCase(),
        phone: dto.phone,
        passwordHash,
        role: dto.role,
        profileImage: dto.profileImage,
      },
    });

    const tokens = await this.generateTokens(user);
    await this.storeRefreshToken(user.id, tokens.refreshToken);

    return {
      message: 'Registration successful',
      data: {
        user: this.usersService.toSafeUser(user),
        tokens,
      },
    };
  }

  async login(dto: LoginDto) {
    const user = await this.usersService.findByEmail(dto.email);
    if (!user?.isActive) {
      throw new UnauthorizedException('Invalid email or password.');
    }

    const isPasswordValid = await bcrypt.compare(
      dto.password,
      user.passwordHash,
    );
    if (!isPasswordValid) {
      throw new UnauthorizedException('Invalid email or password.');
    }

    const tokens = await this.generateTokens(user);
    await this.storeRefreshToken(user.id, tokens.refreshToken);

    return {
      message: 'Login successful',
      data: {
        user: this.usersService.toSafeUser(user),
        tokens,
      },
    };
  }

  async refreshToken(dto: RefreshTokenDto) {
    const payload = await this.verifyRefreshToken(dto.refreshToken);
    const user = await this.usersService.findById(payload.sub);

    if (!user?.isActive || !user.refreshTokenHash) {
      throw new UnauthorizedException('Invalid refresh token.');
    }

    const isRefreshTokenValid = await bcrypt.compare(
      dto.refreshToken,
      user.refreshTokenHash,
    );
    if (!isRefreshTokenValid) {
      throw new UnauthorizedException('Invalid refresh token.');
    }

    const tokens = await this.generateTokens(user);
    await this.storeRefreshToken(user.id, tokens.refreshToken);

    return {
      message: 'Token refreshed successfully',
      data: { tokens },
    };
  }

  async logout(userId: string) {
    await this.prisma.user.update({
      where: { id: userId },
      data: { refreshTokenHash: null },
    });

    return {
      message: 'Logout successful',
      data: {},
    };
  }

  async getMe(userId: string): Promise<{ data: SafeUser }> {
    const user = await this.usersService.findById(userId);
    if (!user?.isActive) {
      throw new UnauthorizedException('Invalid authentication credentials.');
    }

    return { data: this.usersService.toSafeUser(user) };
  }

  async forgotPassword(dto: ForgotPasswordDto) {
    const user = await this.usersService.findByEmail(dto.email);

    if (user) {
      const resetToken = randomBytes(32).toString('hex');
      const passwordResetTokenHash = await bcrypt.hash(
        resetToken,
        this.tokenSaltRounds,
      );
      const passwordResetExpiresAt = new Date(Date.now() + 1000 * 60 * 30);

      await this.prisma.user.update({
        where: { id: user.id },
        data: { passwordResetTokenHash, passwordResetExpiresAt },
      });
    }

    return {
      message:
        'If an account exists for this email, password reset instructions will be sent.',
      data: {},
    };
  }

  async resetPassword(dto: ResetPasswordDto) {
    const users = await this.prisma.user.findMany({
      where: {
        passwordResetTokenHash: { not: null },
        passwordResetExpiresAt: { gt: new Date() },
      },
    });

    const user = await this.findUserByResetToken(users, dto.token);
    if (!user) {
      throw new BadRequestException('Invalid or expired password reset token.');
    }

    const passwordHash = await bcrypt.hash(
      dto.password,
      this.passwordSaltRounds,
    );
    await this.prisma.user.update({
      where: { id: user.id },
      data: {
        passwordHash,
        passwordResetTokenHash: null,
        passwordResetExpiresAt: null,
        refreshTokenHash: null,
      },
    });

    return {
      message: 'Password reset successful',
      data: {},
    };
  }

  private async assertUniqueEmailAndPhone(email: string, phone: string) {
    const [existingEmail, existingPhone] = await Promise.all([
      this.usersService.findByEmail(email),
      this.usersService.findByPhone(phone),
    ]);

    if (existingEmail) {
      throw new ConflictException('Email is already registered.');
    }

    if (existingPhone) {
      throw new ConflictException('Phone number is already registered.');
    }
  }

  private async generateTokens(user: User): Promise<AuthTokens> {
    const payload = {
      sub: user.id,
      email: user.email,
      role: user.role,
    };

    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(payload, {
        secret: this.configService.getOrThrow<string>('jwt.accessSecret'),
        expiresIn: this.getJwtExpiration('jwt.accessExpiresIn'),
      }),
      this.jwtService.signAsync(payload, {
        secret: this.configService.getOrThrow<string>('jwt.refreshSecret'),
        expiresIn: this.getJwtExpiration('jwt.refreshExpiresIn'),
      }),
    ]);

    return { accessToken, refreshToken };
  }

  private getJwtExpiration(configKey: string): SignOptions['expiresIn'] {
    return this.configService.getOrThrow<SignOptions['expiresIn']>(configKey);
  }

  private async storeRefreshToken(userId: string, refreshToken: string) {
    const refreshTokenHash = await bcrypt.hash(
      refreshToken,
      this.tokenSaltRounds,
    );

    await this.prisma.user.update({
      where: { id: userId },
      data: { refreshTokenHash },
    });
  }

  private async verifyRefreshToken(refreshToken: string) {
    try {
      return await this.jwtService.verifyAsync<{
        sub: string;
        email: string;
        role: UserRole;
      }>(refreshToken, {
        secret: this.configService.getOrThrow<string>('jwt.refreshSecret'),
      });
    } catch {
      throw new UnauthorizedException('Invalid refresh token.');
    }
  }

  private async findUserByResetToken(users: User[], token: string) {
    for (const user of users) {
      if (
        user.passwordResetTokenHash &&
        (await bcrypt.compare(token, user.passwordResetTokenHash))
      ) {
        return user;
      }
    }

    return null;
  }
}
