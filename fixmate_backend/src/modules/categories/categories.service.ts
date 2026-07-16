import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateCategoryDto } from './dto/create-category.dto';
import { UpdateCategoryDto } from './dto/update-category.dto';

@Injectable()
export class CategoriesService {
  constructor(private readonly prisma: PrismaService) {}

  findActive() {
    return this.prisma.category.findMany({
      where: { isActive: true },
      orderBy: { name: 'asc' },
    });
  }

  findAllForAdmin() {
    return this.prisma.category.findMany({
      orderBy: { createdAt: 'desc' },
    });
  }

  async create(dto: CreateCategoryDto) {
    try {
      return await this.prisma.category.create({
        data: {
          name: dto.name.trim(),
          slug: this.createSlug(dto.name),
          icon: dto.icon?.trim(),
          description: dto.description?.trim(),
          isActive: dto.isActive ?? true,
        },
      });
    } catch (error) {
      this.handleUniqueCategoryError(error);
      throw error;
    }
  }

  async update(id: string, dto: UpdateCategoryDto) {
    await this.ensureCategoryExists(id);

    try {
      return await this.prisma.category.update({
        where: { id },
        data: {
          ...(dto.name
            ? { name: dto.name.trim(), slug: this.createSlug(dto.name) }
            : {}),
          ...(dto.icon !== undefined ? { icon: dto.icon?.trim() } : {}),
          ...(dto.description !== undefined
            ? { description: dto.description?.trim() }
            : {}),
          ...(dto.isActive !== undefined ? { isActive: dto.isActive } : {}),
        },
      });
    } catch (error) {
      this.handleUniqueCategoryError(error);
      throw error;
    }
  }

  async remove(id: string) {
    await this.ensureCategoryExists(id);
    await this.prisma.category.delete({ where: { id } });

    return { deleted: true };
  }

  private async ensureCategoryExists(id: string) {
    const category = await this.prisma.category.findUnique({
      where: { id },
    });

    if (!category) {
      throw new NotFoundException('Category not found.');
    }

    return category;
  }

  private createSlug(name: string) {
    return name
      .trim()
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '');
  }

  private handleUniqueCategoryError(error: unknown) {
    if (
      error instanceof Prisma.PrismaClientKnownRequestError &&
      error.code === 'P2002'
    ) {
      throw new ConflictException('Category name already exists.');
    }
  }
}
