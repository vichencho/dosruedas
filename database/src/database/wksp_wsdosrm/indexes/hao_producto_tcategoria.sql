create index wksp_wsdosrm.hao_producto_tcategoria on
    wksp_wsdosrm.hao_tproducto (
        producto_tcategoria
    );


-- sqlcl_snapshot {"hash":"909149cd0499a87cac5238f38089d843bb7036ab","type":"INDEX","name":"HAO_PRODUCTO_TCATEGORIA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_PRODUCTO_TCATEGORIA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_TCATEGORIA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}