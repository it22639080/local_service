import { Body, Controller, Get, Param, Patch, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { ProviderApprovalStatus, UserRole } from '@prisma/client';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { ProvidersService } from '../providers/providers.service';
import { FeatureProviderDto } from './dto/feature-provider.dto';

@ApiTags('admin providers')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN)
@Controller('admin/providers')
export class AdminProvidersController {
  constructor(private readonly providersService: ProvidersService) {}

  @Get()
  @ApiOperation({ summary: 'List all providers' })
  async findAll() {
    return { data: await this.providersService.findAllForAdmin() };
  }

  @Get('pending')
  @ApiOperation({ summary: 'List pending provider applications' })
  async findPending() {
    return { data: await this.providersService.findPendingForAdmin() };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get provider details for admin' })
  async findOne(@Param('id') id: string) {
    return { data: await this.providersService.findOneForAdmin(id) };
  }

  @Patch(':id/approve')
  @ApiOperation({ summary: 'Approve provider' })
  @ApiOkResponse({ description: 'Provider approved.' })
  async approve(@Param('id') id: string) {
    return {
      message: 'Provider approved',
      data: await this.providersService.updateStatusForAdmin(
        id,
        ProviderApprovalStatus.APPROVED,
      ),
    };
  }

  @Patch(':id/reject')
  @ApiOperation({ summary: 'Reject provider' })
  async reject(@Param('id') id: string) {
    return {
      message: 'Provider rejected',
      data: await this.providersService.updateStatusForAdmin(
        id,
        ProviderApprovalStatus.REJECTED,
      ),
    };
  }

  @Patch(':id/suspend')
  @ApiOperation({ summary: 'Suspend provider' })
  async suspend(@Param('id') id: string) {
    return {
      message: 'Provider suspended',
      data: await this.providersService.updateStatusForAdmin(
        id,
        ProviderApprovalStatus.SUSPENDED,
      ),
    };
  }

  @Patch(':id/feature')
  @ApiOperation({ summary: 'Feature or unfeature provider' })
  async feature(@Param('id') id: string, @Body() dto: FeatureProviderDto) {
    return {
      message: dto.isFeatured ? 'Provider featured' : 'Provider unfeatured',
      data: await this.providersService.featureForAdmin(id, dto.isFeatured),
    };
  }
}
