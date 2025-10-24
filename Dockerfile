FROM node:20-slim AS builder

WORKDIR /app

# Copy package.json and package-lock.json first to leverage Docker cache
COPY package.json package-lock.json ./

# Install all dependencies (including dev dependencies required for the build process)
# 'npm ci' ensures a clean, reproducible installation based on package-lock.json
RUN npm ci

# Copy all application files
COPY . .

# Build the application (e.g., transpile TypeScript to JavaScript)
# This command should be defined in your package.json scripts (e.g., "build": "tsc")
RUN npm run build

# Prune development dependencies to minimize the node_modules directory
# This step is crucial for reducing the size of the production image.
RUN npm prune --production

FROM node:20-slim AS runner

# Create a non-root user and group for security best practices.
# Using --system creates a system user, suitable for containers.
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 --ingroup nodejs nodejs

WORKDIR /app

# Copy only the necessary production dependencies from the builder stage.
# These dependencies were pruned in the builder stage to exclude dev dependencies.
COPY --from=builder /app/node_modules ./node_modules

# Copy the compiled application code (e.g., the 'dist' folder) from the builder stage.
# This ensures only the runnable JavaScript is in the final image, not the source TypeScript.
# Adjust the path '/app/dist' if your build output is elsewhere.
COPY --from=builder /app/dist ./dist

# Set proper ownership for the application directory to the non-root user.
# This ensures the 'nodejs' user has permissions to read/execute the app files.
RUN chown -R nodejs:nodejs /app

# Expose the port on which the Express application listens.
# This informs Docker that the container listens on this port at runtime.
EXPOSE 3000

# Set environment variables
# NODE_ENV=production enables production optimizations and disables verbose logging.
ENV NODE_ENV=production

# Switch to the non-root user for running the application.
# This is a critical security measure to prevent the application from running with root privileges.
USER nodejs

# Define the command to run the application.
# Assumes your build script outputs to 'dist' and the main entry file is 'index.js'.
# Adjust "dist/index.js" to your application's entry point.
CMD ["node", "dist/index.js"]