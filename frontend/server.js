
const express = require('express');

const app = express();
const PORT = 3000;

// Local development default.
// Docker Compose will override this with http://backend:5000
const BACKEND_URL =
    process.env.BACKEND_URL || 'http://127.0.0.1:5000';

// Middleware
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

// Student Registration Form
app.get('/', (req, res) => {
    res.send(`
        <!DOCTYPE html>
        <html>
        <head>
            <title>Student Registration Form</title>

            <style>
                * {
                    box-sizing: border-box;
                }

                body {
                    font-family: Arial, sans-serif;
                    background: #eef2f7;
                    display: flex;
                    justify-content: center;
                    align-items: center;
                    min-height: 100vh;
                    margin: 0;
                }

                .container {
                    background: white;
                    width: 380px;
                    padding: 30px;
                    border-radius: 12px;
                    box-shadow: 0 4px 15px rgba(0,0,0,0.12);
                }

                h2 {
                    text-align: center;
                    color: #2563eb;
                    margin-bottom: 25px;
                }

                label {
                    display: block;
                    margin-top: 12px;
                    font-weight: bold;
                }

                input, select {
                    width: 100%;
                    padding: 12px;
                    margin-top: 7px;
                    border: 1px solid #ccc;
                    border-radius: 5px;
                }

                button {
                    width: 100%;
                    padding: 13px;
                    margin-top: 22px;
                    background: #2563eb;
                    color: white;
                    border: none;
                    border-radius: 5px;
                    font-size: 16px;
                    cursor: pointer;
                }

                button:hover {
                    background: #1d4ed8;
                }
            </style>
        </head>

        <body>
            <div class="container">

                <h2>Student Registration</h2>

                <form action="/register" method="POST">

                    <label>Full Name</label>
                    <input
                        type="text"
                        name="name"
                        placeholder="Enter your full name"
                        required
                    >

                    <label>Email Address</label>
                    <input
                        type="email"
                        name="email"
                        placeholder="Enter your email"
                        required
                    >

                    <label>Select Course</label>
                    <select name="course" required>
                        <option value="">Choose a course</option>
                        <option value="Python">Python</option>
                        <option value="Java">Java</option>
                        <option value="Web Development">Web Development</option>
                        <option value="DevOps">DevOps</option>
                        <option value="Data Science">Data Science</option>
                    </select>

                    <label>Mobile Number</label>
                    <input
                        type="tel"
                        name="mobile"
                        placeholder="Enter 10-digit mobile number"
                        pattern="[0-9]{10}"
                        maxlength="10"
                        required
                    >

                    <button type="submit">Register Now</button>

                </form>

            </div>
        </body>
        </html>
    `);
});


// Receive registration and send it to Flask
app.post('/register', async (req, res) => {

    console.log('Registration request received');
    console.log('Form data:', req.body);

    try {
        const { name, email, course, mobile } = req.body;

        if (!name || !email || !course || !mobile) {
            return res.status(400).send(
                'Please complete all registration fields.'
            );
        }

        console.log('Connecting to Flask:', BACKEND_URL);

        // Send registration data to Flask
        const response = await fetch(
            `${BACKEND_URL}/register`,
            {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    name,
                    email,
                    course,
                    mobile
                })
            }
        );

        // Read Flask response safely
        const responseText = await response.text();

        console.log('Flask status:', response.status);
        console.log('Flask response:', responseText);

        let result;

        try {
            result = JSON.parse(responseText);
        } catch (error) {
            console.error('Flask returned non-JSON response');

            return res.status(502).send(
                'Invalid response from Flask backend. Check the Flask server.'
            );
        }

        if (!response.ok) {
            return res.status(response.status).send(`
                <h2>Registration Failed</h2>
                <p>${result.message || 'Unable to submit registration'}</p>
                <a href="/">Go Back</a>
            `);
        }

        // Success page
        res.send(`
            <!DOCTYPE html>
            <html>
            <head>
                <title>Registration Successful</title>
            </head>
            <body style="font-family: Arial; text-align: center; padding: 50px;">

                <h2 style="color: green;">
                    ${result.message}
                </h2>

                <p>Your student registration has been saved.</p>

                <a href="/">Register Another Student</a>

            </body>
            </html>
        `);

    } catch (error) {
        console.error('Registration connection error:', error);

        res.status(500).send(`
            <h2>Unable to connect to Flask backend</h2>
            <p>${error.message}</p>
            <a href="/">Go Back</a>
        `);
    }
});


// Handle unknown routes
app.use((req, res) => {
    res.status(404).send('Page not found');
});


// Start Express server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Express frontend running at http://localhost:${PORT}`);
    console.log('Flask backend URL:', BACKEND_URL);
});









