create index wksp_wsdosrm.idx_notif_estatus on
    wksp_wsdosrm.drm_tnotificacion (
        notif_estatus
    );


-- sqlcl_snapshot {"hash":"61325b5333b843f288d80a854138c7ea3e45de6f","type":"INDEX","name":"IDX_NOTIF_ESTATUS","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_ESTATUS</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_ESTATUS</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}