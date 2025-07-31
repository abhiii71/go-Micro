package catalog

import (
	"context"
	"encoding/json"
	"errors"
	"log"

	elastic "gopkg.in/olivere/elastic.v5"
)

var (
	ErrNotFound = errors.New("Entity not found")
)

type Repository interface {
	Close() error
	PutProducts(ctx context.Context, p Product) error
	GetProductById(ctx context.Context, id string) (*Product, error)
	ListProducts(ctx context.Context, skip, take uint64) ([]Product, error)
	ListProductsById(ctx context.Context, id []string) ([]Product, error)
	SearchProducts(ctx context.Context, query string, skip, take uint64) ([]Product, error)
}

type elasicRepository struct {
	client *elastic.Client
}

type productDocument struct {
	Name        string `json:"name"`
	Description string `json:"description"`
	Price       string `json:"price"`
}

func NewElasticRepository(url string) (Repository, error) {
	client, err := elastic.NewClient(
		elastic.SetURL(url),
		elastic.SetSniff(false),
	)
	if err != nil {
		return nil, err
	}
	return &elasicRepository(client), nil
}

func (r *elasicRepository) Close() {

}

func (r *elasicRepository) PutProducts(ctx context.Context, p Product) error {
	_, err := r.client.Index().Index("catalog").Type("product").Id(p.ID).BodyJson(productDocument{
		Name: p.Name, Description: p.Description, Price: p.Price}).Do(ctx)

	return err
}

func (r *elasicRepository) GetProductById(ctx context.Context, id string) (*Product, error) {

	res, err := r.client.Get().Index("catalog").Type("product").Id(p.ID).Do(ctx)
	if err != nil {
		return nil, err
	}
	if !res.Found {
		return nil, ErrNotFound
	}

	p := productDocument{}
	if err = json.Unmarshal(*res.Source, &p); err != nil {
		return nil, err
	}

	return &Product{ID: id, Name: p.Name, Description: p.Description, Price: p.Price}, err
}

func (r *elasicRepository) ListProducts(ctx context.Context, skip, take uint64) ([]Product, error) {

	res, err := r.client.Search().Index("catalog").Type("product").Query(elastic.NewMatchAllQuery()).From(int(skip)).Size(int(take)).Do(ctx)
	if err != nil {
		return nil, err
	}

	products := []Product{}

	for _, hit := range res.Hits.Hits {
	p:
		ProductDocument{}
		if err := json.Unmarshal(*hit.Source, &p); err == nil {
			products = append(products, Product{
				ID:          hit.Id,
				Name:        p.Name,
				Description: p.Description,
				Price:       p.Price,
			})
		}
	}

	return products, err
}

func (r *elasicRepository) ListProductsById(ctx context.Context, id []string) ([]Product, error) {

	items := []*elastic.MultiGetItem{}
	for _, id := range ids {
		items = append(items, elastic.NewMultiGetItem().Index("catalog").Type("product").Id(id))
	}

	res, err := client.MultiGet().Add(items...).Do(ctx)
	if err != nil {
		log.Println(err)
		return nil, err
	}

	products := []Product{}
	for _, doc := range res.Docs {
		p := ProductDocument{}
		if err = json.Unmarshal(*doc.Source, &p); err != nil {
			products = append(products, Product{ID: doc.Id, Name: p.Name, Description: p.Description, Price: p.Price})
		}
	}
	return products, nil
}

func (r *elasicRepository) SearchProducts(ctx context.Context, query string, skip, take uint64) ([]Product, error) {
	res, err := r.client.Search().Index("catalog").Type("product").Query(elastic.NewMultiMatchQuery(query, "name", "description")).From(int(skip)).Size(int(take)).Do(ctx)
	if err != nil {
		log.Println(err)
		return nil, err
	}

	products := []Product{}

	for _, hit := range res.Hits.Hits {
		p := ProductDocument{}
		if err = json.Unmarshal(*hit.Source, &p); err == nil {
			products = append(products, Product{ID: hit.Id, Name: p.Name, Description: p.Description, Price: p.Price})
		}
	}
	return products, err
}
