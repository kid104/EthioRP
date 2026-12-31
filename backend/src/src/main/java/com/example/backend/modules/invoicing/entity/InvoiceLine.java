package com.example.backend.modules.invoicing.entity;
import jakarta.persistence.*; import java.math.BigDecimal;
@Entity @Table(name="invoicing_document_lines")
public class InvoiceLine {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="invoice_id") private Invoice invoice;
 @Column(name="product_id") private Long productId;
 @Column(nullable=false,length=250) private String description;
 @Column(nullable=false,precision=19,scale=4) private BigDecimal quantity=BigDecimal.ONE;
 @Column(name="unit_price",nullable=false,precision=19,scale=4) private BigDecimal unitPrice=BigDecimal.ZERO;
 @Column(nullable=false,precision=9,scale=4) private BigDecimal discount=BigDecimal.ZERO;
 @Column(name="tax_rate",nullable=false,precision=9,scale=4) private BigDecimal taxRate=BigDecimal.ZERO;
 @Column(nullable=false,precision=19,scale=4) private BigDecimal subtotal=BigDecimal.ZERO;
 @Column(name="tax_amount",nullable=false,precision=19,scale=4) private BigDecimal taxAmount=BigDecimal.ZERO;
 public Long getId(){return id;} public Invoice getInvoice(){return invoice;} public void setInvoice(Invoice v){invoice=v;} public Long getProductId(){return productId;} public void setProductId(Long v){productId=v;}
 public String getDescription(){return description;} public void setDescription(String v){description=v;} public BigDecimal getQuantity(){return quantity;} public void setQuantity(BigDecimal v){quantity=v;}
 public BigDecimal getUnitPrice(){return unitPrice;} public void setUnitPrice(BigDecimal v){unitPrice=v;} public BigDecimal getDiscount(){return discount;} public void setDiscount(BigDecimal v){discount=v;}
 public BigDecimal getTaxRate(){return taxRate;} public void setTaxRate(BigDecimal v){taxRate=v;} public BigDecimal getSubtotal(){return subtotal;} public void setSubtotal(BigDecimal v){subtotal=v;}
 public BigDecimal getTaxAmount(){return taxAmount;} public void setTaxAmount(BigDecimal v){taxAmount=v;}
}
