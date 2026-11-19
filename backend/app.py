
from flask import Flask, request, jsonify
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from dotenv import load_dotenv
import os
import re

app = Flask(__name__)

load_dotenv()

MONGO_URI = os.getenv("MONGO_URI")

if not MONGO_URI:
    raise ValueError("MONGO_URI is missing from .env")

client = MongoClient(
    MONGO_URI,
    serverSelectionTimeoutMS=10000
)

db = client["mydatabase"]
collection = db["form_data"]


@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "message": "Registration backend is running!"
    }), 200


@app.route("/register", methods=["POST"])
def register():
    try:
        data = request.get_json(silent=True)

        if not data:
            return jsonify({
                "message": "Invalid JSON data"
            }), 400

        name = str(data.get("name", "")).strip()
        email = str(data.get("email", "")).strip()
        course = str(data.get("course", "")).strip()
        mobile = str(data.get("mobile", "")).strip()

        if not all([name, email, course, mobile]):
            return jsonify({
                "message": "All fields are required"
            }), 400

        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
            return jsonify({
                "message": "Invalid email address"
            }), 400

        if not re.fullmatch(r"[0-9]{10}", mobile):
            return jsonify({
                "message": "Mobile number must contain 10 digits"
            }), 400

        registration = {
            "name": name,
            "email": email,
            "course": course,
            "mobile": mobile
        }

        collection.insert_one(registration)

        return jsonify({
            "message": "Registration submitted successfully!"
        }), 201

    except PyMongoError as error:
        print("MongoDB error:", error)

        return jsonify({
            "message": "Unable to save registration"
        }), 500

    except Exception as error:
        print("Error:", error)

        return jsonify({
            "message": "Registration failed"
        }), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)



