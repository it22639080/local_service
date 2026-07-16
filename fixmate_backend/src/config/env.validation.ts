type Environment = Record<string, string | undefined>;

const requiredVariables = [
  'DATABASE_URL',
  'JWT_ACCESS_SECRET',
  'JWT_REFRESH_SECRET',
  'REDIS_URL',
] as const;

export function validateEnvironment(config: Environment) {
  const missingVariables = requiredVariables.filter((key) => !config[key]);

  if (missingVariables.length > 0) {
    throw new Error(
      `Missing required environment variables: ${missingVariables.join(', ')}`,
    );
  }

  const port = Number(config.PORT ?? 3000);
  if (!Number.isInteger(port) || port <= 0) {
    throw new Error('PORT must be a positive integer.');
  }

  const nodeEnv = config.NODE_ENV ?? 'development';
  const allowedEnvironments = ['development', 'test', 'production'];
  if (!allowedEnvironments.includes(nodeEnv)) {
    throw new Error(
      `NODE_ENV must be one of: ${allowedEnvironments.join(', ')}.`,
    );
  }

  return {
    ...config,
    NODE_ENV: nodeEnv,
    PORT: port,
  };
}
