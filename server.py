
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import subprocess
import json
import math

# Server configuration
HOST = "127.0.0.1"
PORT = 8000

# Docker image name
IMAGE = "shopping-refund-calculator:latest"

# Project folder
BASE_DIR = Path(__file__).resolve().parent


# Validate numerical input
def validate_number(value, minimum, maximum):

    if type(value) not in (int, float):
        raise ValueError("Invalid numerical input.")

    if not math.isfinite(value):
        raise ValueError("Number must be finite.")

    if not minimum <= value <= maximum:
        raise ValueError(
            f"Value must be between {minimum} and {maximum}."
        )

    return value


# Validate integer input
def validate_integer(value, minimum, maximum):

    if type(value) is not int:
        raise ValueError("A whole number is required.")

    if not minimum <= value <= maximum:
        raise ValueError(
            f"Quantity must be between {minimum} and {maximum}."
        )

    return value


# Convert website data into C program input
def prepare_input(products):

    if not isinstance(products, list):
        raise ValueError("Invalid product information.")

    if not 1 <= len(products) <= 15:
        raise ValueError("Enter between 1 and 15 products.")

    # First input: number of products
    lines = [str(len(products))]

    for product in products:

        if not isinstance(product, dict):
            raise ValueError("Invalid product.")

        name = product["name"]

        if not isinstance(name, str):
            raise ValueError("Invalid product name.")

        name = name.strip()

        # Validate product name for the C character array
        if (
            not name
            or len(name.encode("utf-8")) > 48
            or any(ord(c) < 32 for c in name)
        ):
            raise ValueError("Invalid or too long product name.")

        price = validate_number(
            product["price"], 0.01, 1000000
        )

        quantity = validate_integer(
            product["quantity"], 1, 10000
        )

        discount = validate_number(
            product["discount"], 0, 100
        )

        returned = validate_integer(
            product["returned"], 0, quantity
        )

        refund = validate_number(
            product["refund"], 0, 100
        )

        restocking = validate_number(
            product["restocking"], 0, 100
        )

        # Match the input order in refund.c
        lines.extend([
            name,
            str(price),
            str(quantity),
            str(discount),
            str(returned),
            str(refund),
            str(restocking)
        ])

    return "\n".join(lines) + "\n"


# Execute the C calculator inside Docker
def run_calculator(input_data):

    result = subprocess.run(
        [
            "docker",
            "run",
            "--rm",
            "-i",
            "--network", "none",
            IMAGE
        ],
        input=input_data,
        capture_output=True,
        text=True,
        encoding="utf-8",
        timeout=30
    )

    if result.returncode != 0:
        raise RuntimeError(
            result.stderr.strip() or "Docker execution failed."
        )

    return result.stdout


# Handle website requests
class CalculatorHandler(BaseHTTPRequestHandler):

    # Send a JSON response
    def send_json(self, status, data):

        response = json.dumps(data).encode("utf-8")

        self.send_response(status)

        self.send_header(
            "Content-Type",
            "application/json; charset=utf-8"
        )

        self.send_header("Content-Length", str(len(response)))

        self.end_headers()

        self.wfile.write(response)


    # Display the HTML website
    def do_GET(self):

        if self.path in ("/", "/index.html"):

            try:

                html = (BASE_DIR / "index.html").read_bytes()

                self.send_response(200)

                self.send_header(
                    "Content-Type",
                    "text/html; charset=utf-8"
                )

                self.send_header("Content-Length", str(len(html)))

                self.end_headers()

                self.wfile.write(html)

            except FileNotFoundError:

                self.send_json(
                    404,
                    {"error": "index.html was not found."}
                )

        else:

            self.send_json(
                404,
                {"error": "Page not found."}
            )


    # Receive calculator information from the website
    def do_POST(self):

        if self.path != "/calculate":

            self.send_json(
                404,
                {"error": "Invalid endpoint."}
            )

            return

        try:

            # Read incoming JSON data
            content_length = int(
                self.headers.get("Content-Length", 0)
            )

            if not 0 < content_length <= 65536:
                raise ValueError("Invalid request size.")

            request_body = self.rfile.read(content_length)

            data = json.loads(request_body)

            if not isinstance(data, dict):
                raise ValueError("Invalid request.")

            products = data["products"]

            # Prepare input for refund.c
            input_data = prepare_input(products)

            # Run Docker container
            output = run_calculator(input_data)

            # Return successful calculation
            self.send_json(
                200,
                {"output": output}
            )

        except (ValueError, KeyError, TypeError) as error:

            self.send_json(
                400,
                {"error": str(error)}
            )

        except subprocess.TimeoutExpired:

            self.send_json(
                504,
                {"error": "Calculator execution timed out."}
            )

        except FileNotFoundError:

            self.send_json(
                500,
                {"error": "Docker was not found."}
            )

        except Exception as error:

            self.send_json(
                500,
                {"error": str(error)}
            )


# Start the Python server
if __name__ == "__main__":

    server = ThreadingHTTPServer(
        (HOST, PORT),
        CalculatorHandler
    )

    print("====================================")
    print("Shopping Refund Calculator Server")
    print("====================================")
    print(f"Website: http://{HOST}:{PORT}")
    print("Press Ctrl+C to stop the server.")

    try:

        server.serve_forever()

    except KeyboardInterrupt:

        print("\nServer stopped.")

    finally:

        server.server_close()

