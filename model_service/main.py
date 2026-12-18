from fastapi import FastAPI
from pydantic import BaseModel, Field
from sim_inference import infer_live

app = FastAPI(title="Sim-to-Dec ML API")

class ShipmentInput(BaseModel):
    order_city: str = Field(min_length=1, max_length=100)
    order_country: str = Field(min_length=1, max_length=100)
    customer_city: str = Field(min_length=1, max_length=100)
    customer_country: str = Field(min_length=1, max_length=100)
    sales_per_customer: float = Field(gt=0, le=10000000)
    lat: float | None = Field(default=None, ge=-90, le=90)
    lon: float | None = Field(default=None, ge=-180, le=180)

@app.post("/infer_live")
def infer_live_api(payload: ShipmentInput):
    return infer_live(**payload.model_dump())

@app.get("/health")
def health():
    return {"status": "ready"}
