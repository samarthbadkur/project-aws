import router from "express";

const Router = router.Router();

Router.get("/", (req, res) => {
  res.status(200).json({ message: "Hello from docker v2!" });
});

Router.get("/health", (req, res) => {
  res.status(200).json({ status: "Everything good here" });
});

export default Router;