#Name : Keele Mokoena
# Stage 1: Compile the C program
FROM gcc:14 AS builder

WORKDIR /app

COPY refund.c .

# Compile C source code
RUN gcc -std=c11 -Wall -Wextra -O2 refund.c -o refund-calculator

# Stage 2: Create the runtime image
FROM debian:bookworm-slim

WORKDIR /app

# Copy compiled program from builder stage
COPY --from=builder /app/refund-calculator .

# Start the calculator
CMD ["./refund-calculator"]
