import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CategoriesService } from './categories.service';

@ApiTags('categories')
@Controller('categories')
export class CategoriesController {
  constructor(private readonly categoriesService: CategoriesService) {}

  @Get()
  @ApiOperation({ summary: 'List active service categories' })
  @ApiOkResponse({ description: 'Active categories returned.' })
  async findActive() {
    return {
      data: await this.categoriesService.findActive(),
    };
  }
}
