import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { AdminService } from './admin.service';
import { AdminQueryDto } from './dto/admin-query.dto';
import { ComplaintActionDto } from './dto/complaint-action.dto';

@ApiTags('admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN)
@Controller('admin')
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  @Get('dashboard')
  @ApiOperation({ summary: 'Get admin dashboard overview' })
  async dashboard() {
    return { data: await this.adminService.dashboard() };
  }

  @Get('users')
  @ApiOperation({ summary: 'List users for admin' })
  async users(@Query() query: AdminQueryDto) {
    return { data: await this.adminService.users(query) };
  }

  @Get('users/:id')
  @ApiOperation({ summary: 'Get user details for admin' })
  async userById(@Param('id') id: string) {
    return { data: await this.adminService.userById(id) };
  }

  @Patch('users/:id/activate')
  @ApiOperation({ summary: 'Activate user' })
  async activateUser(@Param('id') id: string) {
    return {
      message: 'User activated',
      data: await this.adminService.setUserActive(id, true),
    };
  }

  @Patch('users/:id/suspend')
  @ApiOperation({ summary: 'Suspend user' })
  async suspendUser(@Param('id') id: string) {
    return {
      message: 'User suspended',
      data: await this.adminService.setUserActive(id, false),
    };
  }

  @Get('payments')
  @ApiOperation({ summary: 'List platform payments' })
  async payments(@Query() query: AdminQueryDto) {
    return { data: await this.adminService.payments(query) };
  }

  @Get('revenue')
  @ApiOperation({ summary: 'Get revenue summary' })
  async revenue() {
    return { data: await this.adminService.revenue() };
  }

  @Get('reviews')
  @ApiOperation({ summary: 'List reviews for moderation' })
  async reviews(@Query() query: AdminQueryDto) {
    return { data: await this.adminService.reviews(query) };
  }

  @Patch('reviews/:id/hide')
  @ApiOperation({ summary: 'Hide review' })
  async hideReview(@Param('id') id: string) {
    return {
      message: 'Review hidden',
      data: await this.adminService.hideReview(id),
    };
  }

  @Delete('reviews/:id')
  @ApiOperation({ summary: 'Delete review' })
  async deleteReview(@Param('id') id: string) {
    return {
      message: 'Review deleted',
      data: await this.adminService.deleteReview(id),
    };
  }

  @Get('complaints')
  @ApiOperation({ summary: 'List complaints' })
  async complaints(@Query() query: AdminQueryDto) {
    return { data: await this.adminService.complaints(query) };
  }

  @Get('complaints/:id')
  @ApiOperation({ summary: 'Get complaint details' })
  async complaintById(@Param('id') id: string) {
    return { data: await this.adminService.complaintById(id) };
  }

  @Patch('complaints/:id/resolve')
  @ApiOperation({ summary: 'Resolve complaint' })
  async resolveComplaint(
    @Param('id') id: string,
    @Body() dto: ComplaintActionDto,
  ) {
    return {
      message: 'Complaint updated',
      data: await this.adminService.resolveComplaint(id, dto),
    };
  }

  @Get('featured-providers')
  @ApiOperation({ summary: 'List featured providers and boosts' })
  async featuredProviders(@Query() query: AdminQueryDto) {
    return { data: await this.adminService.featuredProviders(query) };
  }

  @Get('subscriptions')
  @ApiOperation({ summary: 'List provider subscriptions' })
  async subscriptions(@Query() query: AdminQueryDto) {
    return { data: await this.adminService.subscriptions(query) };
  }
}
