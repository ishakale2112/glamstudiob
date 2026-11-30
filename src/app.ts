import Fastify from "fastify";
import cors from "@fastify/cors";
import swagger from "@fastify/swagger";
import swaggerUI from "@fastify/swagger-ui";

export async function buildApp() {
    const app = Fastify({
        logger: true
    });

    await app.register(cors, {
        origin: "http://localhost:4200"
    });

    await app.register(swagger, {
        openapi: {
            info: {
                title: "GlamStudio API",
                description: "Makeup Artist Business Management System",
                version: "1.0.0"
            }
        }
    });

    await app.register(swaggerUI, {
        routePrefix: "/documentation"
    });

    app.get("/", async () => {
        return {
            message: "Welcome to GlamStudio API"
        };
    });

    app.get("/health", async () => {
        return {
            status: "running",
            application: "GlamStudio"
        };
    });

    return app;
}