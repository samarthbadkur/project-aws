# We could optimize this Dockerfile by using a multi-stage build. This way, we can separate the build environment from the runtime environment, which can help reduce the size of the final image and improve security.
# Using alpine as the base image for the runtime stage can also help reduce the size of the final image, as alpine is a minimal Linux distribution. However, since we are using Node.js, we need to ensure that we have the necessary dependencies installed in the alpine image to run our application.
# alpine images are smaller than the standard node images, but they may require additional setup to get everything working correctly. For example, you may need to install additional packages or libraries that are required by your application. Additionally, you may need to ensure that your application is compatible with the alpine image, as some applications may have issues running in a minimal environment.

# 2nd step for optimization: Frequently changing layers should be placed towards the end of the Dockerfile. This way, when you make changes to your code, you won't have to rebuild the entire image, which can save time during development.

# Multi-stage build allows us to use one stage for building the application and another stage for running the application. This way, we can keep the final image small and only include the necessary files for running the application.
# The files copy from the builder stage to the runner stage are only the compiled JavaScript files and the node_modules folder, which are necessary for running the application. The source TypeScript files and other build-related files are not included in the final image, which helps reduce the size of the image and improve security.
FROM node:24 as builder

WORKDIR /build

COPY package*.json .
RUN npm install

COPY src/ src/
COPY tsconfig.json tsconfig.json

# this will create the dist folder with the compiled js files
# the dist folder is defined in the tsconfig.json file as the outDir
# the build script in the package.json file will run the tsc command to compile the ts files to js files
RUN npm run build

# Stage 2: Create the final image
FROM node:24 as runner

WORKDIR /app

COPY --from=builder build/package.json .
COPY --from=builder build/node_modules node_modules
COPY --from=builder build/dist dist/

EXPOSE 8000

CMD ["npm", "start"]
# What is this arm or amd?
# The base image "node:24" is a multi-architecture image that supports both ARM and AMD architectures. When you build the Docker image, it will automatically pull the appropriate version of the Node.js runtime based on the architecture of the host machine. This means that if you are building on an ARM-based machine (like Apple Silicon), it will pull the ARM version of Node.js, and if you are building on an AMD-based machine (like most traditional PCs), it will pull the AMD version. 
# Set X86_64 architecture in AWS task definition to ensure that task is created successfully.

# How API is fetched from the browser in AWS?
# Now we have deployed the service using task defintion. If you go to load balancer, you will see the DNS name of the load balancer. You can use that DNS name to access the API from the browser. The load balancer will route the request to the appropriate task running in the ECS cluster, and you will be able to see the response from the API in the browser.

# Container Patterns: There are multiple container patterns that can be used in a microservices architecture. Some common patterns include:
# 1. Sidecar Pattern: In this pattern, a secondary container (the sidecar) is deployed alongside the main application container. The sidecar can be used for tasks such as logging, monitoring, or proxying requests. This allows the main application container to focus on its core functionality while the sidecar handles auxiliary tasks.
# 2. Adapter Pattern: In this pattern, an adapter container is used to translate between different protocols or data formats. This can be useful when integrating with legacy systems or when different services use different communication protocols. Example: If one service uses REST and another uses gRPC, an adapter container can be used to convert between the two protocols.
# 3. Ambassador Pattern: In this pattern, an ambassador container is used to handle communication between services. The ambassador acts as a proxy, forwarding requests from one service to another. This can help decouple services and allow for more flexible communication patterns. Example: If you have multiple microservices that are deployed in containers, now if you have to set up networks so that they can communicate with each other, this is very complex. Instead, you can use an ambassador container that acts as a proxy for all the services, and the services can communicate with each other through the ambassador container. This way, you don't have to worry about setting up complex networks between the services, and you can easily scale the services independently of each other.
# 4. Work Queue Pattern: In this pattern, a work queue is used to manage tasks that need to be processed asynchronously. A worker container can be used to consume tasks from the queue and process them in the background. This can help improve the performance and scalability of the application by offloading time-consuming tasks to the worker container. Example: One container can be responsible for handling incoming requests and adding tasks to a work queue, while another container can be responsible for consuming tasks from the queue and processing them in the background. This way, the application can handle a large number of requests without being blocked by time-consuming tasks.
# 5. Init Container Pattern: In this pattern, an init container is used to perform initialization tasks before the main application container starts. The init container can be used to set up the environment, perform database migrations, or run any other necessary setup tasks. This can help ensure that the main application container starts with the correct configuration and dependencies. Example: An init container can be used to run database migrations before the main application container starts, ensuring that the database schema is up to date before the application starts processing requests. The init container closes after it finishes its task, and the main application container starts with the correct database schema in place. This can help prevent issues that may arise from running the application with an outdated database schema. The difference between the init and sidecar pattern is that the init container runs before the main application container starts, while the sidecar container runs alongside the main application container. The init container is used for initialization tasks that need to be completed before the application starts, while the sidecar container is used for auxiliary tasks that can run concurrently with the main application.
